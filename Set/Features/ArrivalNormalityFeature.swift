import Foundation
import RxSwift

/// Categorical feature that encodes if a user has arrived earlier, as normal, or later than normal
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
      let checkIn = SetSDK.instance.checkInSketch.find(byAssociation: input.id)
      else { return nil }

    let value = SetSDK.instance.checkInSketch.valueOf(date, inTimeZone: checkIn.timeZone)
    let probability = checkIn.cdf(value)
    let normality: TimeNormality
    if probability <= 0.05 {
      normality = .early
    } else if probability >= 0.95 {
      normality = .late
    } else {
      normality = .normal
    }
    let vector = normality.encode()

    return (
      normality,
      Feature(name: name, created: now, header: header, vector: vector, version: version, association: input.id)
    )
  }

}
