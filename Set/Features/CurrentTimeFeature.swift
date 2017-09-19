import Foundation
import RxSwift

/// Current time
internal final class CurrentTimeFeature: FeatureProducer {
  typealias T = Date

  let state: Variable<(Date, Feature)?> = Variable(nil)

  var name = "currentTime"
  var header = Date.header

  func produce(input: FeatureProducerInput) -> (Date, Feature)? {
    let vector: [Double] = input.date.encode().map { Double($0) }

    return (
      input.date,
      toFeature(vector, date: input.date)
    )
  }

}
