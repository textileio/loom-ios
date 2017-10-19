import Foundation

/// Categorical feature that encodes if a user has arrived earlier, as normal, or later than normal
// TODO: Should probably test this for edge cases that might wraparound?
internal final class ArrivalNormalityFeature: SketchSketchFeatureProducer {
  typealias T = PlaceNormalityFeature.Value
  typealias S = Occurrences
  let source: Occurrences

  let state: Variable<(PlaceNormalityFeature.Value, Feature)?> = Variable(nil)

  let name = "arrivalNormality"
  let header = PlaceNormalityFeature.Value.header

  init(source: Occurrences) {
    self.source = source
  }

  func produce(input: FeatureProducerInput) -> (PlaceNormalityFeature.Value, Feature)? {
    guard let place = input.place,
          let histogram = source.find(byAssociation: place.id) else {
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

    let state: PlaceNormalityFeature.Value
    if abs(dist) <= stdDev * 2 { // If we're within two standard deviations of the mean...
      state = .normal(place: place)
    } else if dist < 0 { // If we have a negative distance...
      state = .early(place: place)
    } else { // If we have a positive distance...
      state = .late(place: place)
    }
    let vector: [Double] = state.encode()

    return (state, toFeature(vector, date: input.date, association: place.id))
  }
}
