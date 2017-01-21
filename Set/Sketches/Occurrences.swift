import Foundation
import RxCocoa
import RxSwift
import Sketches

class Occurrences: Sketch {

  var id: String
  var histograms: Set<Histogram>

  /// For Hashable
  var hashValue: Int {
    return id.hashValue
  }

  init(_ histograms: Set<Histogram> = [], id: String? = nil) {
    self.id = id ?? UUID().uuidString
    self.histograms = histograms
  }

  /// Adds an input to the sketch
  func add(_ input: SketchUpdate<Place>) -> SketchUpdate<Histogram> {
    var update = SketchUpdate<Histogram>()

    if let addedPlace = input.added {
      let newHistogram = Histogram(id: addedPlace.id)
      _ = newHistogram.add(Double(addedPlace.lastUpdate))
      histograms.insert(newHistogram)
      update.added = newHistogram
    }

    if let mergedPlaces = input.merged {
      if let primary = find(byId: mergedPlaces.0.id),
        let secondary = find(byId: mergedPlaces.1.id) {
        let merged = merge(primary, with: secondary)
        update.merged = (merged, secondary)
      }
    }

    return update
  }

  func merge(_ primary: Histogram, with: Histogram, kmax: Int? = nil) -> Histogram {
    if with.count == 0 { // Probably using sum here
      return primary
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
    _ = primary.trim()
    return primary
  }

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
