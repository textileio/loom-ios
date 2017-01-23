import Foundation
import RealmSwift
import RxSwift
import RxRealm
import Sketches

protocol Histograms: Sketch {
  /// String identifier
  var id: String { get }
  /// Collection of occurence histograms
  var histograms: Set<Histogram> { get set }
  /// Realm realm
  var realm: Realm { get }
  /// Dispose bag
  var disposeBag: DisposeBag! { get }

  /// For Hashable
  var hashValue: Int { get }
}

extension Histograms {

  /**
   Merges two histograms.

   - Parameters:
   - primaryId: Id of histogram to update
   - withId: Id of histogram to merge into primary

   - Returns: A tuple containing histogram sketch update and bin sketch update.
   */
  mutating func merge(_ primaryId: String, withId: String, kmax: Int? = nil) -> (SketchUpdate<Histogram>, SketchUpdate<Bin>) {
    guard let primary = find(byId: primaryId), let with = find(byId: withId) else {
      return (SketchUpdate<Histogram>(), SketchUpdate<Bin>())
    }
    var update = SketchUpdate<Histogram>()

    if with.count == 0 { // Probably using sum here
      return (update, SketchUpdate<Bin>())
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

    let binUpdate = primary.trim()

    update.merged.append((primary, with))
    update.changed.insert(primary)
    histograms.remove(with)
    update.removed.insert(with)
    return (update, binUpdate)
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
