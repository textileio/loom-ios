import Foundation
import RxSwift

/// Probability proportion of time a user spends at a given place between 11am and 3pm
internal final class ElevenToThreeProportionFeature: SketchSketchFeatureProducer {
  typealias T = Double
  typealias S = Occurrences
  let source: Occurrences

  let state: Variable<(Double, Feature)?> = Variable(nil)
  var tickId: String?

  let name = "elevenToThreeProportion"
  let header = ["proportion"]

  let start: Double = Date.oneHour * 11
  let window: Double = Date.oneHour * 4

  init(source: Occurrences) {
    self.source = source
  }

  func produce(input: FeatureProducerInput) -> (Double, Feature)? {
    guard
      let place = input.place,
      let histogram = source.find(byAssociation: place.id)
      else { return nil }

    let state: Double = histogram.probWindow(start, withWindow: window, isCentered: false, withWrap: false)

    return (
      state,
      toFeature([state], date: input.date, association: place.id, tickId: input.tickId)
    )
  }

}
