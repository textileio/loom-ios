import Foundation
import RxCocoa
import RxSwift
import RealmSwift
import Sketches

/// Sketch of occurence histograms for each places
class Occurrences: Histograms {

  /// String identifier
  var id: String
  /// Collection of occurence histograms
  var histograms: Set<Histogram>
  /// Realm realm
  var realm: Realm!

  /// For Hashable
  var hashValue: Int {
    return id.hashValue
  }

  /**
   Initializes a new collection of occurence histograms.

   - Parameters:
   - histograms: A set of histograms to seed with
   - id: Optional string identifier

   - Returns: A sketch of occurence histograms.
   */
  init(_ histograms: Set<Histogram> = [], realm: Realm) {
    self.id = UUID().uuidString
    self.histograms = histograms
    self.realm = realm
  }

  /**
   Handles a places sketch update.
   1) Creates a new histogram with a single occurence (time) from the added place
   2) Merges the two histograms corresponding to the two merged places

   - Parameters:
   - input: A places sketch update

   - Returns: A histogram sketch update.
   */
  func add(_ input: SketchUpdate<Place>) -> SketchUpdate<Histogram> {
    var update = SketchUpdate<Histogram>()

    if let addedPlace = input.added {
      let newHistogram = Histogram(id: addedPlace.id)
      _ = newHistogram.add(Double(addedPlace.lastUpdate.timeIntervalSince1970)) // write these bin changes to realm
      histograms.insert(newHistogram)
      update.added = newHistogram
    }

    input.merged.forEach { mergedPlaces in
      if let primary = find(byId: mergedPlaces.0.id),
        let secondary = find(byId: mergedPlaces.1.id) {
        _ = merge(primary, with: secondary) // write these bin changes to realm
        update.merged.append((primary, secondary))
        update.changed.insert(primary)
        histograms.remove(secondary)
        update.removed.insert(secondary)
      }
    }

    return update.distinct()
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
