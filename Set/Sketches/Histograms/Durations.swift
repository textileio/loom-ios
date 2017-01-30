import Foundation
import RxSwift
import Sketches

/// Used for the argument type of Durations.add()
struct DurationsInput {
  let id: String
  let duration: Double?

  init(id: String, duration: Double?) {
    self.id = id // this will be added transition id from a transition's update
    self.duration = duration // this will be state's end - start
  }
}

/// Sketch of duration histograms for each state
class Durations: Histograms {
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

    var histogram = Histogram(id: input.id, kmax: 128, isGrowable: false)
    if let idx = histograms.index(of: histogram) {
      histogram = histograms[idx]
      update.changed.insert(histogram)
    } else {
      histograms.insert(histogram)
      update.added.insert(histogram)
    }
    var mergedBinUpdates =  SketchUpdate<Bin>()
    if let duration = input.duration {
      /// fill a record every 15 minutes up to 12 hours
      var binUpdates = [SketchUpdate<Bin>]()
      for i in 0..<seedBinCount {
        binUpdates.append(histogram.add(Double(i) * seedBinStride))
      }
      // add our new value
      binUpdates.append(histogram.add(duration))
      mergedBinUpdates = SketchUpdate.merge(binUpdates)
    }
    return (update.distinct(), mergedBinUpdates.distinct())
  }

}
