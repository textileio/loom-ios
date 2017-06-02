import Foundation
import RxSwift

internal protocol SetNetConfiguration {
  var name: String { get }
  var header: [String] { get }
  var layers: [Int] { get }
  var length: Int { get }
  var activateFunction: String { get }
  var learningRate: Float { get }
  var coreTypes: [FeatureType] { get }
  var dynamicTypes: [(String, Int)] { get } // dynamic feature type name, vector length
  var version: Int { get }
  var startingBiases: [[Float]] { get }
  var startingWeights: [[Float]] { get }

  func interpret(collection: SetFeatureCollection, output: FeatureVector) -> (association: String?, values: [Double])?
  func validate(logs: [SetNetLog], value: Double, date: Date, association: String?) -> [SetNetLog]
}

extension SetNetConfiguration {
  func interpret(collection: SetFeatureCollection, output: FeatureVector) -> (association: String?, values: [Double])? {
    return nil
  }
  func validate(logs: [SetNetLog], value: Double, date: Date, association: String?) -> [SetNetLog] {
    return []
  }
}

internal final class SetNet {

  private(set) var logs: [SetNetLog]
  private let network: FeedfowardNeuralNetwork!
  let config: SetNetConfiguration

  lazy private(set) var logUpdates: Observable<SketchUpdate<SetNetLog>> = self.latestLogUpdate
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
    .share()
  private let latestLogUpdate: Variable<SketchUpdate<SetNetLog>?> = Variable(nil)

  lazy private(set) var logRemovals: Observable<SketchUpdate<SetNetLog>> = self.latestLogRemoval
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
    .share()
  private let latestLogRemoval: Variable<SketchUpdate<SetNetLog>?> = Variable(nil)

  init(configuration: SetNetConfiguration, logs: [SetNetLog] = []) {
    self.config = configuration
    self.logs = logs

    var inputVectorLength = FeatureState.vectorLength(types: config.coreTypes)
    for type in config.dynamicTypes {
      inputVectorLength += type.1
    }
    let networkSize: [Int] = [inputVectorLength] + config.layers + [config.length]
    self.network = FeedfowardNeuralNetwork(size: networkSize, activateFunction: config.activateFunction)
    if config.startingBiases.count > 0 || config.startingWeights.count > 0 {
      if !self.network.updateNetwork(biases: config.startingBiases, weights: config.startingWeights) {
        fatalError("Update network failed")
      }
    }
  }

  func feed(collection: SetFeatureCollection) -> SetFeature? {

    // Feed collection vector into the network
    let result = network.feedforward(collection.toVector())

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
    let log = SetNetLog(name: config.name, created: collection.created, input: collection, output: feature)

    // Append log to local in-mem storage
    logs.append(log)

    // Send an update
    var update = SketchUpdate<SetNetLog>()
    update.added.insert(log)
    latestLogUpdate.value = update

    return feature
  }

  func validate(value: Double, date: Date, association: String?) {
    let correctedLogs = config.validate(logs: logs, value: value, date: date, association: association)

    var update = SketchUpdate<SetNetLog>()
    for log in correctedLogs {

      // Send update with corrected logs
      update.changed.insert(log)

      // Back-propagate with the corrected output
      if let target = log.correction {
        network.backpropagate(log.input.toVector(), target: target.vector, learningRate: config.learningRate)
      }
    }
    latestLogUpdate.value = update

    // Delete existing logs from local storage. We use a different stream for this part
    // so that the deletions won't by synced.
    var cleanup = SketchUpdate<SetNetLog>()
    for log in logs {
      cleanup.removed.insert(log)
    }
    latestLogRemoval.value = cleanup
    logs.removeAll()
  }

}
