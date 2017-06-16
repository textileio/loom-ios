import Foundation
import RxSwift

internal enum SetNetCapability {
  case log
  case learn
}

internal struct SetNetLayerConfiguration {
  let name: String
  let activation: DifferentiableActivation
  let weights: Matrix<Double>
  let biases: Matrix<Double>
}

internal protocol SetNetConfiguration {
  var name: String { get }
  var header: [String] { get }

  var layers: [SetNetLayerConfiguration] { get }
  var optimizer: SGD? { get }

  var coreFeatureTypes: [FeatureType] { get }
  var dynamicFeatureTypes: [(String, Int)] { get } // dynamic feature type name, vector length
  var columnMasks: [FeatureVectorMask] { get }
  var outputVectorSize: Int { get }

  var version: Int { get }
  var capabilities: [SetNetCapability] { get }

  func interpret(collection: SetFeatureCollection, output: FeatureVector) -> (association: String?, values: [Double])?
  func validate(logs: [SetNetLog], value: Double, date: Date, association: String?) -> [SetNetLog]
}

extension SetNetConfiguration {

  var outputVectorSize: Int {
    guard let lastLayer = layers.last else { return 0 }
    return lastLayer.weights.columns
  }

  func validate(logs: [SetNetLog], value: Double, date: Date, association: String?) -> [SetNetLog] {
    return []
  }
}

internal final class SetNet {

  private(set) var logs: [SetNetLog]
  private let inputVectorLength: Int
  private let vectorMask: [Int]
  private let network: Model

  let config: SetNetConfiguration

  lazy private(set) var localLogUpdates: Observable<SketchUpdate<SetNetLog>> = self.latestLocalLogUpdate
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
    .share()
  private let latestLocalLogUpdate: Variable<SketchUpdate<SetNetLog>?> = Variable(nil)

  lazy private(set) var remoteLogUpdates: Observable<SketchUpdate<SetNetLog>> = self.latestRemoteLogUpdate
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
    .share()
  private let latestRemoteLogUpdate: Variable<SketchUpdate<SetNetLog>?> = Variable(nil)

  init(configuration: SetNetConfiguration, logs: [SetNetLog] = []) {
    self.config = configuration
    self.logs = logs

    // Build the vector mask
    var mask: [Int] = []
    let allTypes = config.coreFeatureTypes.map { ($0.rawValue, $0.vectorLength) } + config.dynamicFeatureTypes.map { $0 }
    for type in allTypes {
      if let column = config.columnMasks.first(where: { $0.name == type.0 }) {
        guard column.mask.count == type.1 else {
          fatalError("Found mask with incorrect vector size")
        }
        mask += column.mask
      } else {
        mask += [Int](repeating: 1, count: type.1)
      }
    }
    self.vectorMask = mask
    self.inputVectorLength = mask.count

    guard let firstLayer = config.layers.first else {
      fatalError("Net missing first layer")
    }

    self.network = Model(inputSize: firstLayer.weights.rows, optimizer: config.optimizer)
    for layer in config.layers {
      self.network.add(layer: Dense(units: layer.weights.columns,
                                    activation: layer.activation,
                                    kernelInitializer: External(external: layer.weights),
                                    biasInitializer: External(external: layer.biases)))
    }
    if let optimizer = config.optimizer {
      optimizer.setCache(layers: self.network.layers)
    }
  }

  func execute(collection: SetFeatureCollection) -> SetNetLog? {
    let input = collection.toVector(withMask: self.vectorMask)
    guard input.count == inputVectorLength else { return nil }

    // Feed collection vector into the network
    let result = network.predict(input: [input])

    // Get the output bins and interpret the result values
    guard
      let output = result.last,
      let interpretation = config.interpret(collection: collection, output: output)
      else { return nil }

    // Create the feature that will be passed to the global state for others to consume
    let feature = SetFeature(name: config.name,
                             created: collection.created,
                             header: config.header,
                             values: interpretation.values,
                             vector: output,
                             version: config.version,
                             association: interpretation.association)

    // Create a log
    return SetNetLog(name: config.name, created: collection.created, input: collection, output: feature)
  }

  func feed(collection: SetFeatureCollection) -> SetFeature? {

    // Execute the model
    guard let log = execute(collection: collection) else { return nil }

    // Create an update
    var update = SketchUpdate<SetNetLog>()
    update.added.insert(log)

    if config.capabilities.contains(.learn) {
      // Append log to local in-mem storage
      logs.append(log)
    }

    // Send local update
    latestLocalLogUpdate.value = update

    if config.capabilities.contains(.log) {
      // Send remote update
      latestRemoteLogUpdate.value = update
    }

    return log.output
  }

  func validate(value: Double, date: Date, association: String?) {
    guard config.capabilities.contains(.learn) else { return }

    let correctedLogs = config.validate(logs: logs, value: value, date: date, association: association)

    var remoteUpdate = SketchUpdate<SetNetLog>()
    for log in correctedLogs {
      remoteUpdate.changed.insert(log)

      // Back-propagate with the corrected output
      // TODO: Do this for all logs not just corrected
      // TODO: What to do with the output?
      if let target = log.correction {
        _ = network.train(input: Matrix<Double>([log.input.toVector(withMask: vectorMask)]),
                          target: Matrix<Double>([target.vector]))
      }
    }

    // Send remote update with corrected logs
    if config.capabilities.contains(.log) {
      latestRemoteLogUpdate.value = remoteUpdate
    }

    // Delete existing logs from local storage.
    var localUpdate = SketchUpdate<SetNetLog>()
    for log in logs {
      localUpdate.removed.insert(log)
    }
    latestLocalLogUpdate.value = localUpdate
    logs.removeAll()
  }

}
