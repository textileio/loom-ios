import Foundation
import RxSwift

internal protocol SetNetConfiguration {
  var name: String { get }
  var header: [String] { get }
  var coreTypes: [FeatureTypes] { get }

  func getFeatureValues(net: SetNet) -> [Double]?
}

extension SetNetConfiguration {
  func getFeatureValues(net: SetNet) -> [Double]? {
    return nil
  }
}

internal final class SetNet {

  lazy private(set) var input: Observable<SetFeatureCollection> = self.latestInput
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
    .share()

  lazy private(set) var output: Observable<SetFeature> = self.latestFeature
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
    .share()

  let latestInput: Variable<SetFeatureCollection?> = Variable(nil)
  private(set) var latestOutput: [FeatureVector] = []
  let latestFeature: Variable<SetFeature?> = Variable(nil)

  let config: SetNetConfiguration
  private let network: FeedfowardNeuralNetwork!

  init(configuration: SetNetConfiguration) {
    self.config = configuration
    self.network = FeedfowardNeuralNetwork(size: [44, 4, 5, config.header.count], activateFunction: "sigmoid")
  }

  func feed(collection: SetFeatureCollection) -> SetFeature? {

    // Features are received in the order they're requested
    latestInput.value = collection

    // Feed collection vector into the network
    latestOutput = network.feedforward(collection.toVector())

    // Get the output bins and interpret the result values
    guard
      let output = latestOutput.last,
      let values = config.getFeatureValues(net: self)
      else { return nil }

    // Update the latest feature
    latestFeature.value = SetFeature(name: config.name, created: Date(), header: config.header, values: values, vector: output)

    // Return the feature to the global state for others to consume
    return latestFeature.value
  }

}
