import Foundation
import RxSwift

/// Predicted probability of dwelling at a place for an additional 15 min, 1 hr, 8 hrs, 16 hrs, and longer
internal class DwellDurationFeature: FeatureProducer, Consumer {
  typealias E = DurationPredictionBounds
  typealias I = Dwell

  let state: Variable<DurationPredictionBounds?> = Variable(nil)
  let input: Variable<Dwell?> = Variable(nil)
  let output: Variable<Feature?> = Variable(nil)

  var name = "checkInOccurrences"
  var header = Occurrences.BinBoundary.all.map { $0.description }

  func produce(atDate date: Date = now) -> (DurationPredictionBounds, Feature)? {
    let boundaries: [Durations.BinBoundary] = Durations.BinBoundary.all
    guard
      let input = input.value,
      let encoded = SetSDK.instance.dwellTimesSketch.encode(id: input.id, duration: input.duration, boundaries: boundaries),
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
      Feature(name: name, created: now, header: header, vector: encoded.1, version: version, association: input.id)
    )
  }

}
