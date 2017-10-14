import Foundation

/// Predicted probability of arriving at a place between now and 15 mins, 1 hr, 8 hrs, 16 hrs, 24 hrs, and longer
internal final class CheckInOccurrencesFeature: SketchSketchFeatureProducer {
  typealias T = DatePrediction
  typealias S = Occurrences
  let source: Occurrences

  let state: Variable<(DatePrediction, Feature)?> = Variable(nil)

  let name = "checkInOccurrences"
  let header = Occurrences.BinBoundary.header

  init(source: Occurrences) {
    self.source = source
  }

  func produce(input: FeatureProducerInput) -> (DatePrediction, Feature)? {
    let boundaries: [Occurrences.BinBoundary] = Occurrences.BinBoundary.all
    guard let place = input.place,
          let encoded = source.encode(id: place.id, date: input.date, boundaries: boundaries),
          let maxProbability = encoded.1.max(),
          let maxProbabilityIndex = encoded.1.index(of: maxProbability),
          let boundary: Occurrences.BinBoundary = boundaries[safe: maxProbabilityIndex] else {
      return nil
    }
    // This handles the max prediction state
    var center: Date = input.date.addingTimeInterval(boundary.rawValue)
    var window = boundary.rawValue
    
    // Handles finding the midpoint between boundaries for all other states
    if let nextBoundary = boundaries[safe: maxProbabilityIndex + 1] {
      window = (nextBoundary.rawValue - boundary.rawValue)
      center = input.date.addingTimeInterval(boundary.rawValue + window / 2)
    }

    let state: DatePrediction = DatePrediction(center,
                                               window: window,
                                               confidence: maxProbability)

    return (
      state,
      toFeature(encoded.1, date: input.date, association: place.id)
    )
  }
}
