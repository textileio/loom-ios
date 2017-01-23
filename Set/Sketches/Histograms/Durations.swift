import Foundation
import RxSwift
import Sketches

/// Used for the argument type of Durations.add()
struct DurationsInput {
  let id: String
  let duration: Double

  init(id: String, duration: Double) {
    self.id = id // this will be added transition id from a transition's update
    self.duration = duration // this will be state's end - start
  }
}

/// Sketch of duration histograms for each state
class Durations: Histograms {
  /// Collection of duration histograms
  var histograms: Set<Histogram>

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

   - Returns: A histogram sketch update.
   */
  func add(_ input: DurationsInput) -> (SketchUpdate<Histogram>, SketchUpdate<Bin>) {
    var update = SketchUpdate<Histogram>()

    let newHistogram = Histogram(id: input.id)
    /// fill a record every 15 minutes up to 12 hours
    for i in 0..<12*4 {
      _ = newHistogram.add(Double(i*15*60))
    }
    let binUpdates = newHistogram.add(input.duration)
    histograms.insert(newHistogram)

    update.added = newHistogram
    return (update, binUpdates)
  }

}
