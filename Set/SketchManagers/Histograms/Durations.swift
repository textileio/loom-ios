import Foundation
import RxSwift

/// Used for the argument type of Durations.add()
internal struct DurationsInput {
  let id: String
  let duration: Double?
  let type: Histogram.ContainerType

  init(id: String, duration: Double?, type: Histogram.ContainerType) {
    self.id = id // this will be added transition id from a transition's update
    self.duration = duration // this will be state's end - start
    self.type = type
  }
}

/// Sketch of duration histograms for each state
internal final class Durations: Histograms {
  /// Collection of duration histograms
  var histograms: Set<Histogram>
  // The number of bins to seed at the start of a new histogram
  var seedBinCount: Int = 12*4
  // the Double stride between each seed bin
  var seedBinStride: Double = 15 * 60
  /**
   Initializes a new collection of durations histograms.

   - Parameters:
   - histograms: A set of histograms to seed with

   - Returns: A sketch of duration histograms.
   */
  init(histograms: Set<Histogram> = []) {
    self.histograms = histograms
  }
  
  /**
   Adds an input to the sketch.

   - Parameters:
   - input: DurationsInput

   - Returns: A tuple containing histogram sketch update and bin sketch update.
   */
  func add(_ input: DurationsInput) -> (SketchUpdate<Histogram>, SketchUpdate<Bin>) {
    var update = SketchUpdate<Histogram>()
    var binUpdates = [SketchUpdate<Bin>]()
    if let histogram = find(byAssociation: input.id) {
      update.changed.insert(histogram)
      if let duration = input.duration {
        binUpdates.append(histogram.add(duration))
      }
    } else {
      let histogram = Histogram(association: input.id, kmax: 2, isGrowable: true, type: input.type)
      histograms.insert(histogram)
      update.added.insert(histogram)
      if let duration = input.duration {
        binUpdates.append(histogram.add(duration))
      }
    }
    var mergedBinUpdates =  SketchUpdate<Bin>()
    mergedBinUpdates = SketchUpdate.merge(binUpdates)
    return (update.distinct(), mergedBinUpdates.distinct())
  }

  /**
   Get the rank total duration percentile for a given id. This is useful for getting a sense of which duration
   histogram represents the most time spent at a given location/id.

   - Parameters:
   - forId: The ID of the location/id

   - Returns: A Double representing the rank percentile.
   */
  public func rankTotalDurationPercentile(forId id: String, limitTo top: Int?) -> Double? {
    guard let target = find(byAssociation: id) else { return nil }
    // Crude estimate of the sum of the sum of values in all bins
    let targetSumDuration = target.bins.map { Double($0.count) * $0.center }.reduce(0, +)
    var countLower = 0
    for hist in histograms {
      let histSumDuration = hist.bins.map { Double($0.count) * $0.center }.reduce(0, +) // Same crude method
      if histSumDuration <= targetSumDuration {
        countLower += 1
      }
    }
    // pins the fraction to a stable denominator
    if let top = top {
      if countLower + top < histograms.count {
        return 0.0
      }
      return Double(countLower - (histograms.count - top)) / Double(top)
    }
    return Double(countLower) / Double(histograms.count)
  }

}
