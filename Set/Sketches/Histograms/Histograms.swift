import Foundation
import Sketches
import RxSwift
import RealmSwift
import RxRealm

protocol Histograms: Sketch {
  /// String identifier
  var id: String { get }
  /// Collection of occurence histograms
  var histograms: Set<Histogram> { get set }
  /// Realm realm
  var realm: Realm! { get }
  /// Dispose bag
  var disposeBag: DisposeBag! { get }

  /// For Hashable
  var hashValue: Int { get }
}

extension Histograms {

  /**
   Merges two histograms.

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

  func sync(_ update: SketchUpdate<Bin>) {
    if let added = update.added {
      Observable.from(object: RealmMapper.from(added))
        .subscribe(realm.rx.add())
        .addDisposableTo(disposeBag)
    }
    update.changed.forEach { bin in
      Observable.from(object: RealmMapper.from(bin))
        .subscribe(realm.rx.add(update: true))
        .addDisposableTo(disposeBag)
    }
    update.removed.forEach { bin in
      Observable.from(object: RealmMapper.from(bin))
        .subscribe(realm.rx.delete())
        .addDisposableTo(disposeBag)
    }
  }

}
