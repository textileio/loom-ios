import Foundation
import RxCocoa
import RxSwift
import RealmSwift
import Sketches

/// Sketch of occurence histograms for each places
class Occurrences: Sketch {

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
      _ = newHistogram.add(Double(addedPlace.lastUpdate)) // write these bin changes to realm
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

  /**
   Merges two occurence histograms.

   - Parameters:
   - primary: Histogram to update
   - with: Histogram to merge into primary

   - Returns: A tuple containing the id of and distance to the nearest neighbor.
   */
  func merge(_ primary: Histogram, with: Histogram, kmax: Int? = nil) -> SketchUpdate<Bin> {
    if with.count == 0 { // Probably using sum here
      return SketchUpdate<Bin>()
    }
    for bin in with.bins {
      bin.parentId = primary.id
      primary.sortedInsert(bin)
    }
    primary.addCount(with.count)

    if kmax != nil {
      primary.kmax = kmax!
    } else if with.kmax > primary.kmax {
      primary.kmax = with.kmax
    }

    if primary.domainMin == DBL_MAX && with.domainMin != DBL_MAX {
      primary.domainMin = with.domainMin
    } else if with.domainMin != DBL_MAX {
      primary.domainMin = Double(min(primary.domainMin, with.domainMin))
    }
    if primary.domainMax == DBL_MIN && with.domainMax != DBL_MIN {
      primary.domainMax = with.domainMax
    } else if with.domainMax != DBL_MIN {
      primary.domainMax = Double(max(primary.domainMax, with.domainMax))
    }
    return primary.trim()
  }

  /**
   Finds the histogram with the given id.

   - Parameters:
   - byId: The id of the histogram to find

   - Returns: The histogram if found.
   */
  func find(byId id: String) -> Histogram? {
    return histograms.filter{ $0.id == id }.first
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
