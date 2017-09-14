import Foundation
import RxSwift

/// Categorical feature that encodes if a user has arrived earlier, as normal, or later than normal
// TODO: Should probably test this for edge cases that might wraparound?
internal class ArrivalNormalityFeature: FeatureProducer, Consumer {
  typealias E = TimeNormality
  typealias I = Dwell

  let state: Variable<TimeNormality?> = Variable(nil)
  let input: Variable<Dwell?> = Variable(nil)
  let output: Variable<Feature?> = Variable(nil)

  var name = "arrivalNormality"
  var header = TimeNormality.header

  func produce(atDate date: Date = now) -> (TimeNormality, Feature)? {
    guard
      let input = input.value,
      let start = input.start,
      let checkIn = SetSDK.instance.checkInSketch.find(byAssociation: input.id)
      else { return nil }

    let value: Double = SetSDK.instance.checkInSketch.valueOf(start, inTimeZone: checkIn.timeZone)
    let probability: Double = checkIn.cdf(value)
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
