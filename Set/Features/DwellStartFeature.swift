import Foundation
import RxSwift

/// Dwell start time
internal final class DwellStartFeature: FeatureProducer {
  typealias T = Date

  let state: Variable<(Date, Feature)?> = Variable(nil)

  var name = "dwellStart"
  var header = Date.header

  func produce(input: FeatureProducerInput) -> (Date, Feature)? {
    guard
      let place = input.place
      else { return nil }
    let vector: [Double] = place.start.encode().map { Double($0) }

    return (
      place.start,
      toFeature(vector, date: input.date, association: place.id)
    )
  }

}
