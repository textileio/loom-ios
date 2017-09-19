import Foundation
import RxSwift

/// Predicted probability of dwelling at a place for an additional 15 min, 1 hr, 8 hrs, 16 hrs, and longer
internal final class DwellDurationFeature: SketchSketchFeatureProducer {
  typealias T = DurationPredictionBounds
  typealias S = Durations
  let source: Durations

  let state: Variable<(DurationPredictionBounds, Feature)?> = Variable(nil)

  var name = "checkInOccurrences"
  var header = Durations.BinBoundary.all.map { $0.description }

  init(source: Durations) {
    self.source = source
  }

  func produce(input: FeatureProducerInput) -> (DurationPredictionBounds, Feature)? {
    let boundaries: [Durations.BinBoundary] = Durations.BinBoundary.all
    guard
      let place = input.place,
      let encoded = source.encode(id: place.id, duration: place.duration, boundaries: boundaries),
      let maxProbability = encoded.1.max(),
      let maxProbabilityIndex = encoded.1.index(of: maxProbability),
      let boundary: Durations.BinBoundary = boundaries[safe: maxProbabilityIndex]
      else { return nil }

    let state: DurationPredictionBounds
    switch boundary {
    case .zero:
      state = .max(value: .fifteenMinutes, confidence: maxProbability)
    case .fifteenMinutes:
      state = .minMax(minValue: .fifteenMinutes, maxValue: .oneHour, confidence: maxProbability)
    case .oneHour:
      state = .minMax(minValue: .oneHour, maxValue: .eightHours, confidence: maxProbability)
    case .eightHours:
      state = .minMax(minValue: .eightHours, maxValue: .sixteenHours, confidence: maxProbability)
    case .sixteenHours:
      state = .min(value: .sixteenHours, confidence: maxProbability)
    }

    return (
      state,
      toFeature(encoded.1, date: input.date, association: place.id)
    )
  }

}
