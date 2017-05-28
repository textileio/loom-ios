import Foundation
import RxSwift

internal protocol SetNetConfiguration {
  var name: String { get }
  var header: [String] { get }
  var layers: [Int] { get }
  var activateFunction: String { get }
  var coreTypes: [FeatureType] { get }
  var dynamicTypes: [(String, Int)] { get } // dynamic feature type name, vector length
  var version: Int { get }
  var startingBiases: [[Float]] { get }
  var startingWeights: [[Float]] { get }

  func getFeatureValues(collection: SetFeatureCollection, output: FeatureVector) -> [Double]?
}

extension SetNetConfiguration {
  func getFeatureValues(net: SetNet) -> [Double]? {
    return nil
  }
}

internal final class SetNet {

  lazy private(set) var log: Observable<SetNetLog> = self.latestLog
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
    .share()

  let latestLog: Variable<SetNetLog?> = Variable(nil)

  let config: SetNetConfiguration
  private let network: FeedfowardNeuralNetwork!

  init(configuration: SetNetConfiguration) {
    self.config = configuration

    var inputVectorLength = FeatureState.vectorLength(types: config.coreTypes)
    for type in config.dynamicTypes {
      inputVectorLength += type.1
    }
    let networkSize: [Int] = [inputVectorLength] + config.layers + [config.header.count]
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
      let values = config.getFeatureValues(collection: collection, output: output)
      else { return nil }
    let created = Date()

    // Create the feature that will be passed to the global state for others to consume
    let feature = SetFeature(name: config.name, created: created, header: config.header, values: values, vector: output, version: config.version)

    // Update latest log
    latestLog.value = SetNetLog(name: config.name, created: created, input: collection, output: feature)

    return feature
  }

}
