import Foundation

/// Predicted probability of dwelling at a place for an additional 15 min, 1 hr, 8 hrs, 16 hrs, and longer
internal final class DwellDurationFeature: SketchSketchFeatureProducer {

  struct Value {
    let place: CurrentPlace
    let boundaries: [Durations.BinBoundary]
    let prediction: DurationPredictionBounds
  }

  typealias T = Value
  typealias S = Durations
  let source: Durations

  let state: Variable<(Value, Feature)?> = Variable(nil)

  let name = "dwellDuration"
  let header = Durations.BinBoundary.all.map { $0.description }

  init(source: Durations) {
    self.source = source
  }

  func produce(input: FeatureProducerInput) -> (Value, Feature)? {
    let boundaries: [Durations.BinBoundary] = Durations.BinBoundary.all
    guard let place = input.place,
          let encoded = source.encode(id: place.id, duration: place.duration, boundaries: boundaries),
          let maxProbability = encoded.1.max(),
          let maxProbabilityIndex = encoded.1.index(of: maxProbability),
          let boundary: Durations.BinBoundary = boundaries[safe: maxProbabilityIndex] else {
      return nil
    }

    let bounds: DurationPredictionBounds
    switch boundary {
    case .zero:
      bounds = .max(value: .fifteenMinutes, confidence: maxProbability)
    case .fifteenMinutes:
      bounds = .minMax(minValue: .fifteenMinutes, maxValue: .oneHour, confidence: maxProbability)
    case .oneHour:
      bounds = .minMax(minValue: .oneHour, maxValue: .eightHours, confidence: maxProbability)
    case .eightHours:
      bounds = .minMax(minValue: .eightHours, maxValue: .sixteenHours, confidence: maxProbability)
    case .sixteenHours:
      bounds = .minMax(minValue: .sixteenHours, maxValue: .oneDay, confidence: maxProbability)
    case .oneDay:
      bounds = .min(value: .oneDay, confidence: maxProbability)
    }

    return (
      Value(place: place, boundaries: boundaries, prediction: bounds),
      toFeature(encoded.1, date: input.date, association: place.id)
    )
  }
}
