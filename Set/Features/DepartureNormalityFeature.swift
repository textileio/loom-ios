import Foundation
import RxSwift

/// Categorical feature that encodes if a user has departed earlier, as normal, or later than normal
// TODO: Should probably test this for edge cases that might wraparound?
internal final class DepartureNormalityFeature: SketchSketchFeatureProducer {

  internal enum Value: EncodableEnum, CurrentTripProvider {
    case early(trip: CurrentTrip)
    case normal(trip: CurrentTrip)
    case late(trip: CurrentTrip)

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

    var trip: CurrentTrip {
      switch self {
      case .early(let trip):
        return trip
      case .normal(let trip):
        return trip
      case .late(let trip):
        return trip
      }
    }
  }

  typealias T = Value
  typealias S = Occurrences
  let source: Occurrences

  let state: Variable<(Value, Feature)?> = Variable(nil)
  var tickId: String?

  let name = "departureNormality"
  let header = Value.header

  init(source: Occurrences) {
    self.source = source
  }

  func produce(input: FeatureProducerInput) -> (Value, Feature)? {
    guard
      let trip = input.trip,
      let histogram = source.find(byAssociation: trip.startId)
      else { return nil }

    let value: Double = source.valueOf(input.date, inTimeZone: histogram.timeZone)
    let probability: Double = histogram.cdf(value)
    let state: Value
    if probability <= 0.05 {
      state = .early(trip: trip)
    } else if probability >= 0.95 {
      state = .late(trip: trip)
    } else {
      state = .normal(trip: trip)
    }
    let vector: [Double] = state.encode()

    return (
      state,
      toFeature(vector, date: input.date, association: trip.startId, tickId: input.tickId)
    )
  }

}
