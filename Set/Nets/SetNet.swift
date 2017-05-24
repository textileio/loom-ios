import Foundation
import RxSwift

internal protocol SetNetConfiguration {
  var name: String { get }
  var header: [String] { get }
  var coreTypes: [FeatureTypes] { get }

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
    self.network = FeedfowardNeuralNetwork(size: [44, 4, 5, config.header.count], activateFunction: "sigmoid")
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
    let feature = SetFeature(name: config.name, created: created, header: config.header, values: values, vector: output)

    // Update latest log
    latestLog.value = SetNetLog(name: config.name, created: created, input: collection, output: feature)

    return feature
  }

}
