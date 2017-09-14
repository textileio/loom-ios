import Foundation
import RxSwift

/// Probability proportion of time a user spends at a given place between 11am and 3pm
internal class ElevenToThreeProportionFeature: FeatureProducer, Consumer {
  typealias E = Double
  typealias I = Dwell

  let state: Variable<Double?> = Variable(nil)
  let input: Variable<Dwell?> = Variable(nil)
  let output: Variable<Feature?> = Variable(nil)

  var name = "elevenToThreeProportion"
  var header = ["proportion"]

  let start: Double = Date.oneHour * 11
  let window: Double = Date.oneHour * 4

  func produce(atDate date: Date = now) -> (Double, Feature)? {
    guard
      let input = input.value,
      let histogram = SetSDK.instance.occurrencesSketch.find(byAssociation: input.id)
      else { return nil }

    let state: Double = histogram.probWindow(start, withWindow: window, isCentered: false, withWrap: false)

    return (
      state,
      Feature(name: name, created: now, header: header, vector: [state], version: version, association: input.id)
    )
  }

}
