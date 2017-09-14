import Foundation
import RxSwift

/// Median dwell time for a given place, as well as the fraction of the day that this dwell duration encompasses
internal class MedianDwellDurationFeature: FeatureProducer, Consumer {

  struct MedianDwell {
    let duration: TimeInterval
    let median: Double
    let proportion: Double
  }

  typealias E = MedianDwell
  typealias I = Dwell

  let state: Variable<MedianDwell?> = Variable(nil)
  let input: Variable<Dwell?> = Variable(nil)
  let output: Variable<Feature?> = Variable(nil)

  var name = "medianDwellDuration"
  var header = ["median", "fraction_of_median"]
  var version = 2

  func produce(atDate date: Date = now) -> (MedianDwell, Feature)? {
    guard
      let input = input.value,
      let median = SetSDK.instance.dwellTimesSketch.median(id: input.id)
      else { return nil }

    let fraction: Double = input.duration / median.0
    let scaled: Double = fraction > 1.0 ? 1.0 : fraction
    let vector: [Double] = [median.1, scaled]
    let state: MedianDwell = MedianDwell(duration: input.duration, median: median.0, proportion: median.1)

    return (
      state,
      Feature(name: name, created: now, header: header, vector: vector, version: version, association: input.id)
    )
  }

}
