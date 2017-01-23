import Foundation
import RxSwift
import Sketches

/// Used for the argument type of Occurrences.add()
struct OccurrencesInput {
  let id: String
  let date: Date

  init(id: String, date: Date) {
    self.id = id
    self.date = date
  }
}

/// Sketch of occurence histograms for each places
class Occurrences: Histograms {
  /// Collection of occurence histograms
  var histograms: Set<Histogram>

  /**
   Initializes a new collection of occurence histograms.

   - Parameters:
   - histograms: A set of histograms to seed with

   - Returns: A sketch of occurence histograms.
   */
  init(histograms: Set<Histogram> = []) {
    self.histograms = histograms
  }

  /**
   Adds an input to the sketch.

   - Parameters:
   - input: OccurrencesInput

   - Returns: A histogram sketch update.
   */
  func add(_ input: OccurrencesInput) -> (SketchUpdate<Histogram>, SketchUpdate<Bin>) {
    var update = SketchUpdate<Histogram>()

    let newHistogram = Histogram(id: input.id)
    let binUpdates = newHistogram.add(input.date.timeIntervalSince1970)
    histograms.insert(newHistogram)

    update.added = newHistogram
    return (update, binUpdates)
  }

}
