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

func getSecondOfWeek(_ date: Date) -> Double {
  let interval = date.timeIntervalSince1970
  let calendar = Calendar.current
  let startOfWeek = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear,
                                                                 .weekOfYear],
                                                                from: date))?.timeIntervalSince1970
  return interval - (startOfWeek ?? 0)
}

/// Sketch of occurence histograms for each places
class Occurrences: Histograms {
  /// Collection of occurence histograms
  var histograms: Set<Histogram>
  var convertToX: (Date) -> Double

  /**
   Initializes a new collection of occurence histograms.

   - Parameters:
   - histograms: A set of histograms to seed with

   - Returns: A sketch of occurence histograms.
   */
  init(histograms: Set<Histogram> = [], convertToX: @escaping (Date) -> Double = getSecondOfWeek) {
    self.histograms = histograms
    self.convertToX = convertToX 
  }

  /**
   Adds an input to the sketch.

   - Parameters:
   - input: OccurrencesInput

   - Returns: A tuple containing histogram sketch update and bin sketch update.
   */
  func add(_ input: OccurrencesInput) -> (SketchUpdate<Histogram>, SketchUpdate<Bin>) {
    var update = SketchUpdate<Histogram>()

    var histogram = Histogram(id: input.id)
    if let idx = histograms.index(of: histogram) {
      histogram = histograms[idx]
      update.changed.insert(histogram)
    } else {
      histograms.insert(histogram)
      update.added.insert(histogram)
    }
    var binUpdates = histogram.add(convertToX(input.date))

    return (update.distinct(), binUpdates.distinct())
  }
}
