import Foundation

internal protocol Histograms: SketchSketch {
  /// Collection of occurence histograms
  var histograms: Set<Histogram> { get set }
  var realmMapper: RealmMapper? { get }
}

extension Histograms {

  /**
   Merges two histograms.

   - Parameters:
   - primaryId: Id of histogram to update
   - withId: Id of histogram to merge into primary

   - Returns: A tuple containing histogram sketch update and bin sketch update.
   */
  mutating func merge(_ primaryId: String, withId: String, kmax: Int? = nil) {
    guard let with = find(byAssociation: withId) else {
      return
    }

    // This gets split out from the first guard
    // the reason is that sometimes a merge of two places 
    // can happen, when the primary histogram didn't exist yet
    // example, no checkout was ever recorded in the primary place
    // so no checkout histogram had been created yet
    var target = find(byAssociation: primaryId)
    if target == nil {
      let newHist = Histogram(association: primaryId, type: with.type)
      histograms.insert(newHist)
      target = newHist
    }
    guard let primary = target else {
      return
    }

    if with.count == 0 { // Probably using sum here
      histograms.remove(with)
      return
    }

    var changedKeys = [Bin]()
    for bin in with.bins {
      bin.parentId = primary.id
      primary.sortedInsert(bin)
      changedKeys.append(bin)
    }
    primary.addCount(with.count)

    if kmax != nil {
      primary.kmax = kmax!
    } else if with.kmax > primary.kmax {
      primary.kmax = with.kmax
    }
    primary.domainMin = min(with.domainMin, primary.domainMin)
    primary.domainMax = max(with.domainMax, primary.domainMax)

    var binUpdates = primary.trim()
    changedKeys.forEach { binUpdates.changed.insert($0) }
    histograms.remove(with)
  }

  /**
   Removes an instance of a sketch.
   
   - Parameters:
   - byAssociation: Association identifier of Histogram to remove
   
   - Returns: A tuple containing histogram sketch update and bin sketch update.
   */
  mutating func remove(byAssociation association: String) {
    if let gone = histograms.filter({$0.association == association}).first {
      // iterate backward through bins removing them
      for i in stride(from: gone.bins.count-1, through: 0, by: -1) {
        gone.bins.remove(at: i)
      }
      histograms.remove(gone)
    }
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
