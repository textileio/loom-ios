import Foundation
import RxSwift

/// Categorical feature that encodes if a user is at a place earlier, as normal, or later than normal
// TODO: Should probably test this for edge cases that might wraparound?
internal class PlaceNormalityFeature: FeatureProducer, Consumer {
  typealias E = TimeNormality
  typealias I = Dwell

  let state: Variable<TimeNormality?> = Variable(nil)
  let input: Variable<Dwell?> = Variable(nil)
  let output: Variable<Feature?> = Variable(nil)

  var name = "placeNormality"
  var header = TimeNormality.header

  func produce(atDate date: Date = now) -> (TimeNormality, Feature)? {
    guard
      let input = input.value,
      let occurrencesSketch = SetSDK.instance.occurrencesSketch,
      let histogram = occurrencesSketch.find(byAssociation: input.id)
      else { return nil }

    let value: Double = occurrencesSketch.valueOf(date, inTimeZone: histogram.timeZone)
    let probability: Double = histogram.cdf(value)
    let state: TimeNormality
    if probability <= 0.05 {
      state = .early
    } else if probability >= 0.95 {
      state = .late
    } else {
      state = .normal
    }
    let vector: [Double] = state.encode()

    return (
      state,
      Feature(name: name, created: now, header: header, vector: vector, version: version, association: input.id)
    )
  }

}
