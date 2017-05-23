import Foundation
import RxSwift

internal final class SetModel {

  lazy private(set) var input: Observable<SetFeatureCollection> = self.latestInput
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
    .share()

  lazy private(set) var output: Observable<SetFeature> = self.latestOutput
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
    .share()

  private let latestInput: Variable<SetFeatureCollection?> = Variable(nil)
  private let latestOutput: Variable<SetFeature?> = Variable(nil)

  private let network = FeedfowardNeuralNetwork(size: [44, 4, 5, 4], activateFunction: "sigmoid")!

  let name: String
  let header: [String]
  let coreTypes: [FeatureTypes]

  init(name: String, outputHeader header: [String], coreTypes types: FeatureTypes...) {
    self.name = name
    self.header = header
    self.coreTypes = types
  }

  init(name: String, outputHeader header: [String], coreTypes types: [FeatureTypes]) {
    self.name = name
    self.header = header
    self.coreTypes = types
  }

  func feed(collection: SetFeatureCollection) -> SetFeature? {

    // Features are received in the order they're requested
    latestInput.value = collection

    // Feed collection vector into the network
    let prediction = network.feedforward(collection.toVector())

    guard let output = prediction.last else { return nil }

    latestOutput.value = SetFeature(name: name,
                                    created: Date(),
                                    header: header,
                                    values: [], // fix
                                    vector: output)

    // look up feature in collection for place dwell duration, find max prob and it's bin
    // calc. timestamp when those bounds happen

//    {
//      name: "duration_ff_4bin",
//      version: 1,
//      header: ["predicted_duration_start", "predicted_duration_end", "predicted_timestamp_start", "predicted_timestamp_end"],
//      values: ["3600", "21600", "213212500000", "213212600000"]
//      vector: [0.2, 0.1, 0.8, 0.2]
//      created: 213212414231
//    },

//    print(latestOutput.value)
    return latestOutput.value

  }
  
}
