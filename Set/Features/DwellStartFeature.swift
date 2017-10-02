import Foundation
import RxSwift

/// Dwell start time
internal final class DwellStartFeature: FeatureProducer {
  typealias T = CurrentPlace

  let state: Variable<(CurrentPlace, Feature)?> = Variable(nil)
  var tickId: String?

  let name = "dwellStart"
  let header = Date.header

  func produce(input: FeatureProducerInput) -> (CurrentPlace, Feature)? {
    guard
      let place = input.place
      else { return nil }
    let vector: [Double] = place.start.encode().map { Double($0) }

    return (
      place,
      toFeature(vector, date: input.date, association: place.id, tickId: input.tickId)
    )
  }

}
