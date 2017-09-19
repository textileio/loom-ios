import Foundation
import RxSwift

/// Median dwell time for a given place, as well as the fraction of the day that this dwell duration encompasses
internal final class MedianDwellDurationFeature: SketchSketchFeatureProducer {

  struct MedianDwell {
    let duration: TimeInterval
    let median: Double
    let proportion: Double
  }

  typealias T = MedianDwell
  typealias S = Durations
  let source: Durations

  let state: Variable<(MedianDwell, Feature)?> = Variable(nil)

  var name = "medianDwellDuration"
  var header = ["median", "fraction_of_median"]
  var version = 2

  init(source: Durations) {
    self.source = source
  }

  func produce(input: FeatureProducerInput) -> (MedianDwell, Feature)? {
    guard
      let place = input.place,
      let median = source.median(id: place.id)
      else { return nil }

    let fraction: Double = place.duration / median.0
    let scaled: Double = fraction > 1.0 ? 1.0 : fraction
    let vector: [Double] = [median.1, scaled]
    let state: MedianDwell = MedianDwell(duration: place.duration, median: median.0, proportion: median.1)

    return (
      state,
      toFeature(vector, date: input.date, association: place.id)
    )
  }

}
