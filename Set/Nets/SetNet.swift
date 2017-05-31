import Foundation
import RxSwift

internal protocol SetNetConfiguration {
  var name: String { get }
  var header: [String] { get }
  var layers: [Int] { get }
  var length: Int { get }
  var activateFunction: String { get }
  var coreTypes: [FeatureType] { get }
  var dynamicTypes: [(String, Int)] { get } // dynamic feature type name, vector length
  var version: Int { get }
  var startingBiases: [[Float]] { get }
  var startingWeights: [[Float]] { get }

  func interpret(collection: SetFeatureCollection, output: FeatureVector) -> (association: String?, values: [Double])?
  func correct(value: Double, logs: [SetNetLog]) -> [SetNetLog]
}

extension SetNetConfiguration {
  func interpret(collection: SetFeatureCollection, output: FeatureVector) -> (association: String?, values: [Double])? {
    return nil
  }
  func correct(value: Double, logs: [SetNetLog]) -> [SetNetLog] {
    return []
  }
}

internal final class SetNet {

  private var logs: [SetNetLog] = []
  private let network: FeedfowardNeuralNetwork!
  let config: SetNetConfiguration

  init(configuration: SetNetConfiguration) {
    self.config = configuration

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
    let created = Date()

    // Create the feature that will be passed to the global state for others to consume
    let feature = SetFeature(name: config.name,
                             created: created,
                             header: config.header,
                             values: interpretation.values,
                             vector: output,
                             version: config.version,
                             association: interpretation.association)

    // Add log
    logs.append(SetNetLog(name: config.name, created: created, input: collection, output: feature))

    return feature
  }

  func correct(value: Double) -> [SetNetLog] {
    return config.correct(value: value, logs: logs)
  }

}

extension SetNet {
  func correct(value: Double) -> Observable<[SetNetLog]> {
    return Observable.just(self.correct(value: value))
  }
}
