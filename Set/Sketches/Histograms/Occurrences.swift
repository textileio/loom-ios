import Foundation
import RealmSwift
import RxSwift
import RxRealm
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
  /// String identifier
  var id: String
  /// Collection of occurence histograms
  var histograms: Set<Histogram>
  /// Realm mapper
  var mapper: RealmMapper

  /// For Hashable
  var hashValue: Int {
    return id.hashValue
  }

  /**
   Initializes a new collection of occurence histograms.

   - Parameters:
   - mapper: Realm mapper
   - histograms: A set of histograms to seed with

   - Returns: A sketch of occurence histograms.
   */
  init(mapper: RealmMapper, histograms: Set<Histogram> = []) {
    self.id = UUID().uuidString
    self.mapper = mapper
    self.histograms = histograms
  }

  /**
   Adds an input to the sketch.

   - Parameters:
   - input: OccurrencesInput

   - Returns: A histogram sketch update.
   */
  func add(_ input: OccurrencesInput) -> SketchUpdate<Histogram> {
    var update = SketchUpdate<Histogram>()

    let newHistogram = Histogram(id: input.id)
    mapper.write(newHistogram.add(input.date.timeIntervalSince1970),
                 from: RealmMapper.from)
    histograms.insert(newHistogram)
    update.added = newHistogram

    return update
  }

}

// MARK: Hashable

/// Hashable: Equal operator
func == (lhs: Occurrences, rhs: Occurrences) -> Bool {
  return lhs.id == rhs.id
}

/// Hashable: Not-equal operator
func != (lhs: Occurrences, rhs: Occurrences) -> Bool {
  return !(lhs.id == rhs.id)
}
