import Foundation
import RxSwift

/// Categorical feature that encodes if user is at a place longer than their normal dwell times
// TODO: Test to see if using cdf is more appropriate?
internal class IsDwellingLongerFeature: FeatureProducer, Consumer {
  typealias E = Bool
  typealias I = Dwell

  let state: Variable<Bool?> = Variable(nil)
  let input: Variable<Dwell?> = Variable(nil)
  let output: Variable<Feature?> = Variable(nil)

  var name = "isDwellingLonger"
  var header = ["longer"]

  func produce(atDate date: Date = now) -> (Bool, Feature)? {
    guard
      let input = input.value,
      let durationsSketch = SetSDK.instance.durationsSketch,
      let histogram = durationsSketch.find(byAssociation: input.id)
      else { return nil }

    let quantile: Double = histogram.quantiles(0.95) ?? 0.0
    let state: Bool = input.duration > quantile
    let vector: [Double] = state.encode()

    return (
      state,
      Feature(name: name, created: now, header: header, vector: vector, version: version, association: input.id)
    )
  }

}
