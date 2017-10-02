import Foundation
import RxSwift

/// Categorical feature that encodes if user is at a place longer than normal or not
// TODO: Test to see if using cdf is more appropriate?
internal final class PlaceDurationNormalityFeature: SketchSketchFeatureProducer {

  internal enum Value: EncodableEnum, CurrentPlaceProvider {
    case normal(place: CurrentPlace)
    case long(place: CurrentPlace)

    static var header: [String] {
      return ["normal", "long"]
    }

    var place: CurrentPlace {
      switch self {
      case .normal(let place):
        return place
      case .long(let place):
        return place
      }
    }

    var value: Int {
      switch self {
      case .normal:
        return 0
      case .long:
        return 1
      }
    }
  }

  typealias T = Value
  typealias S = Durations
  let source: Durations

  let state: Variable<(Value, Feature)?> = Variable(nil)
  var tickId: String?

  let name = "placeDurationNormality"
  let header = Value.header

  init(source: Durations) {
    self.source = source
  }

  func produce(input: FeatureProducerInput) -> (Value, Feature)? {
    guard
      let place = input.place,
      let histogram = source.find(byAssociation: place.id)
      else { return nil }

    let quantile: Double = histogram.quantiles(0.95) ?? 0.0
    let state: Value
    if place.duration > quantile {
      state = .long(place: place)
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
