import Foundation
import RxSwift

/// Probability proportion of time a user spends at a given place between 9am and 5pm
internal final class NineToFiveProportionFeature: SketchSketchFeatureProducer {
  typealias T = Double
  typealias S = Occurrences
  let source: Occurrences

  let state: Variable<(Double, Feature)?> = Variable(nil)
  var tickId: String?

  let name = "nineToFiveProportion"
  let header = ["proportion"]

  let start: Double = Date.oneHour * 9
  let window: Double = Date.oneHour * 8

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
