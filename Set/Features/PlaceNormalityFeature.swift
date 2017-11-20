import Foundation

/// Categorical feature that encodes if a user is at a place earlier, as normal, or later than normal
internal final class PlaceNormalityFeature: SketchSketchFeatureProducer {

  enum Value: EncodableEnum, CurrentPlaceProvider {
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

  let name = "placeNormality"
  let header = Value.header

  init(source: Occurrences) {
    self.source = source
  }

  func produce(input: FeatureProducerInput) -> (Value, Feature)? {
    guard let place = input.place else {
      return nil
    }
    let histogram = source.find(byAssociation: place.id)
    let state: Value

    if let histogram = histogram {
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

      if abs(dist) <= stdDev * 2 { // If we're within two standard deviations of the mean...
        state = .normal(place: place)
      } else if dist < 0 { // If we have a negative distance...
        state = .early(place: place)
      } else { // If we have a positive distance...
        state = .late(place: place)
      }
    } else {
      state = .normal(place: place)
    }
    let vector: [Double] = state.encode()

    return (state, toFeature(vector, date: input.date, association: place.id))
  }
}
