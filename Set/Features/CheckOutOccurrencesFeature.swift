import Foundation
import RxSwift

/// Predicted probability of departing a place between now and 15 mins, 1 hr, 8 hrs, 16 hrs, 24 hrs, and longer.
internal class CheckOutOccurrencesFeature: FeatureProducer, Consumer {
  typealias E = DatePrediction
  typealias I = Dwell

  let state: Variable<DatePrediction?> = Variable(nil)
  let input: Variable<Dwell?> = Variable(nil)
  let output: Variable<Feature?> = Variable(nil)

  var name = "checkOutOccurrences"
  var header = Occurrences.BinBoundary.all.map { $0.description }

  func produce(atDate date: Date = now) -> (DatePrediction, Feature)? {
    let boundaries: [Occurrences.BinBoundary] = Occurrences.BinBoundary.all
    guard
      let input = input.value,
      let encoded = SetSDK.instance.checkOutSketch.encode(id: input.id, date: date, boundaries: boundaries),
      let maxProbability = encoded.1.max(),
      let maxProbabilityIndex = encoded.1.index(of: maxProbability),
      let boundary: Occurrences.BinBoundary = boundaries[safe: maxProbabilityIndex]
      else { return nil }

    let center: Date = date.addingTimeInterval(boundary.rawValue / 2)
    let state: DatePrediction = DatePrediction(center,
                                               window: boundary.rawValue,
                                               confidence: maxProbability)

    return (
      state,
      Feature(name: name, created: now, header: header, vector: encoded.1, version: version, association: input.id)
    )
  }

}
