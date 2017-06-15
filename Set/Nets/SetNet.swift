import Foundation
import RxSwift

internal enum SetNetCapability {
  case log
  case learn
}

internal protocol SetNetConfiguration {
  var name: String { get }
  var header: [String] { get }
  var layers: [Int] { get }
  var length: Int { get }
  var activateFunction: String { get }
  var learningRate: Float { get }
  var coreFeatureTypes: [FeatureType] { get }
  var dynamicFeatureTypes: [(String, Int)] { get } // dynamic feature type name, vector length
  // A set of feature type names and their columns as 1 hot masks. 
  // 0 is mask, 1 is keep
  // any features without masks will be considered in full
  var columnMasks: [SetVectorMask] { get }
  var version: Int { get }
  var startingBiases: [[Float]] { get }
  var startingWeights: [[Float]] { get }
  var capabilities: [SetNetCapability] { get }

  func interpret(collection: SetFeatureCollection, output: FeatureVector) -> (association: String?, values: [Double])?
  func validate(logs: [SetNetLog], value: Double, date: Date, association: String?) -> [SetNetLog]
}

extension SetNetConfiguration {
  func validate(logs: [SetNetLog], value: Double, date: Date, association: String?) -> [SetNetLog] {
    return []
  }
}

internal final class SetNet {

  private(set) var logs: [SetNetLog]
  private let inputVectorLength: Int
  private let network: FeedfowardNeuralNetwork!
  // converts the columnMasks to an n-length 1 hot of columsn for input
  private let vectorMask: [Int]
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
    var mask = [Int]()
    for type in config.coreFeatureTypes {
      // Handles recording any column masks
      if let column = config.columnMasks.filter({ $0.name == type.rawValue }).first {
        guard column.mask.count == type.vectorLength else {
          fatalError("Masks with incorrect vector size")
        }
        // if so, update our running mask
        mask += column.mask
      } else {
        // if not, update our mask with all 1s
        mask += [Int](repeating: 1, count: type.vectorLength)
      }
    }
    for type in config.dynamicFeatureTypes {
      // Handles recording any column masks
      if let column = config.columnMasks.filter({ $0.name == type.0 }).first {
        guard column.mask.count == type.1 else {
          fatalError("Masks with incorrect vector size")
        }
        // if so, update our running mask
        mask += column.mask
      } else {
        // if not, update our mask with all 1s
        mask += [Int](repeating: 1, count: type.1)
      }
    }

    self.vectorMask = mask
    self.inputVectorLength = mask.count
    let networkSize: [Int] = [mask.count] + config.layers + [config.length]
    self.network = FeedfowardNeuralNetwork(size: networkSize, activateFunction: config.activateFunction)
    if config.startingBiases.count > 0 || config.startingWeights.count > 0 {
      if !self.network.updateNetwork(biases: config.startingBiases, weights: config.startingWeights) {
        fatalError("Update network failed")
      }
    }
  }

  func execute(collection: SetFeatureCollection) -> SetNetLog? {
    let input = collection.toVector(withMask: self.vectorMask)
    guard input.count == inputVectorLength else { return nil }

    // Feed collection vector into the network
    let result = network.feedforward(input)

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

    // Add a log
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
      if let target = log.correction {
        network.backpropagate(log.input.toVector(withMask: self.vectorMask), target: target.vector, learningRate: config.learningRate)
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
