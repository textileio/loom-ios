import Foundation
import RxSwift
import Sketches

protocol Histograms: SketchSketch {
  /// Collection of occurence histograms
  var histograms: Set<Histogram> { get set }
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
    var update = SketchUpdate<Histogram>()
    guard let primary = find(byAssociation: primaryId), let with = find(byAssociation: withId) else {
      return (update, SketchUpdate<Bin>())
    }
    
    if with.count == 0 { // Probably using sum here
      histograms.remove(with)
      update.removed.insert(with)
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
    var binUpdates = primary.trim()

    update.merged.append((primary, with))
    update.changed.insert(primary)
    histograms.remove(with)
    update.removed.insert(with)
    return (update.distinct(), binUpdates.distinct())
  }

  
  /**
   Removes an instance of a sketch.
   
   - Parameters:
   - byAssociation: Association identifier of Histogram to remove
   
   - Returns: A tuple containing histogram sketch update and bin sketch update.
   */
  mutating func remove(byAssociation association: String) -> (SketchUpdate<Histogram>, SketchUpdate<Bin>) {
    var update = SketchUpdate<Histogram>()
    var binUpdate = SketchUpdate<Bin>()
    if let gone = histograms.filter({$0.association == association}).first {
      // iterate backward through bins removing them
      for i in stride(from: gone.bins.count-1, through: 0, by: -1) {
        binUpdate.removed.insert(gone.bins[i])
        gone.bins.remove(at: i)
      }
      histograms.remove(gone)
      update.removed.insert(gone)
    }
    return (update.distinct(), binUpdate.distinct())
  }
  
  /**
   Finds the histogram with the given id.

   - Parameters:
   - byAssociation: Association identifier of Histogram to find

   - Returns: The histogram if found.
   */
  func find(byAssociation association: String) -> Histogram? {
    return histograms.filter{ $0.association == association }.first
  }

}
