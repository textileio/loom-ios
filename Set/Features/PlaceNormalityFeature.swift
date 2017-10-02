import Foundation
import RxSwift

/// Categorical feature that encodes if a user is at a place earlier, as normal, or later than normal
// TODO: Should probably test this for edge cases that might wraparound?
internal final class PlaceNormalityFeature: SketchSketchFeatureProducer {

  internal enum Value: EncodableEnum, CurrentPlaceProvider {
    case early(place: CurrentPlace)
    case normal(place: CurrentPlace)
    case late(place: CurrentPlace)

    static var header: [String] {
      return ["early", "normal", "late"]
    }

    var value: Int {
      switch self {
      case .early:
        return 0
      case .normal:
        return 1
      case .late:
        return 2
      }
    }

    var place: CurrentPlace {
      switch self {
      case .early(let place):
        return place
      case .normal(let place):
        return place
      case .late(let place):
        return place
      }
    }
  }

  typealias T = Value
  typealias S = Occurrences
  let source: Occurrences

  let state: Variable<(Value, Feature)?> = Variable(nil)
  var tickId: String?

  let name = "placeNormality"
  let header = Value.header

  init(source: Occurrences) {
    self.source = source
  }

  func produce(input: FeatureProducerInput) -> (Value, Feature)? {
    guard
      let place = input.place,
      let histogram = source.find(byAssociation: place.id)
      else { return nil }

    let value: Double = source.valueOf(input.date, inTimeZone: histogram.timeZone)
    let probability: Double = histogram.cdf(value)
    let state: Value
    if probability <= 0.05 {
      state = .early(place: place)
    } else if probability >= 0.95 {
      state = .late(place: place)
    } else {
      state = .normal(place: place)
    }
    let vector: [Double] = state.encode()

    return (
      state,
      toFeature(vector, date: input.date, association: place.id, tickId: input.tickId)
    )
  }

}
