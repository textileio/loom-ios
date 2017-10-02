import Foundation
import RxSwift

/// Rank of inbound transitions relative to all other places
internal final class RankTotalDurationPercentileFeature: SketchSketchFeatureProducer {

  internal enum Value: CurrentPlaceProvider, EncodableEnum {
    case rare(place: CurrentPlace)
    case some(place: CurrentPlace)
    case often(place: CurrentPlace)

    static var header: [String] {
      return ["rare", "some", "often"]
    }

    var value: Int {
      switch self {
      case .rare:
        return 0
      case .some:
        return 1
      case .often:
        return 2
      }
    }

    var place: CurrentPlace {
      switch self {
      case .rare(let place):
        return place
      case .some(let place):
        return place
      case .often(let place):
        return place
      }
    }
  }

  typealias T = Value
  typealias S = Durations
  let source: Durations

  let state: Variable<(Value, Feature)?> = Variable(nil)
  var tickId: String?

  let name = "rankTotalDurationPercentile"
  let header = ["percentile"]

  init(source: Durations) {
    self.source = source
  }

  func produce(input: FeatureProducerInput) -> (Value, Feature)? {
    guard
      let place = input.place,
      let percentile = source.rankTotalDurationPercentile(forId: place.id, limitTo: 20)
      else { return nil }

    let state: Value
    if percentile < 0.25 {
      state = .rare(place: place)
    } else if percentile < 0.75 {
      state = .some(place: place)
    } else {
      state = .often(place: place)
    }

    return (
      state,
      toFeature([percentile], date: input.date, association: place.id, tickId: input.tickId)
    )
  }

}
