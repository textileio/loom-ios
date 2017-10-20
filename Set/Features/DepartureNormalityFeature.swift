import Foundation

/// Categorical feature that encodes if a user has departed earlier, as normal, or later than normal
// TODO: Should probably test this for edge cases that might wraparound?
internal final class DepartureNormalityFeature: SketchSketchFeatureProducer {

  enum Value: EncodableEnum, CurrentTripProvider {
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

  let name = "departureNormality"
  let header = Value.header

  init(source: Occurrences) {
    self.source = source
  }

  func produce(input: FeatureProducerInput) -> (Value, Feature)? {
    guard let trip = input.trip,
          let histogram = source.find(byAssociation: trip.startId) else {
      return nil
    }

    // Convert input date to seconds from midnight
    let value: Double = source.valueOf(input.date, inTimeZone: histogram.timeZone)
    // Compute circular mean seconds from midnight (default to midnight?)
    let mean = radians(fromDegrees: (histogram.circularMean(withSpan: (0, TimeInterval.oneDay)) ?? 0.0) / 240)
    // Compute circular standard deviation in seconds from midnight (default to one hour?)
    let stdDev = histogram.circularStd(withSpan: (0, TimeInterval.oneDay)) ?? TimeInterval.oneHour
    // Convert seconds from midnight to radians (1sec = 360/(24 * 3600) = 1/240th deg) = 1 / (240 * (π / 180)) rad
    let radian = radians(fromDegrees: value / 240)
    // Compute distance in radians between value and mean and revert to seconds from midnight
    let dist = degrees(fromRadians: atan2(sin(radian - mean), cos(radian - mean))) * 240

    let state: Value
    if abs(dist) <= stdDev * 2 { // If we're within two standard deviations of the mean...
      state = .normal(trip: trip)
    } else if dist < 0 { // If we have a negative distance...
      state = .early(trip: trip)
    } else { // If we have a positive distance...
      state = .late(trip: trip)
    }
    let vector: [Double] = state.encode()

    return (state, toFeature(vector, date: input.date, association: trip.startId))
  }
}
