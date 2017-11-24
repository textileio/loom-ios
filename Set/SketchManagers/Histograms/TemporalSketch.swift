import Foundation

internal protocol TemporalSketch: SketchSketch {
  // Dictionary of circular histograms [association: histogram]
  var histograms: [String: CircularHistogram] { get set }
}

extension TemporalSketch {

  // Merges two circular histograms.
  //
  // - Parameters:
  //   - primaryId: Id of histogram to update
  //   - withId: Id of histogram to merge into primary
  //
  // - Returns: A tuple containing histogram sketch update and bin sketch update.
  mutating func merge(_ primaryId: String, withId: String) {
    guard let with = find(byAssociation: withId) else { return }

    // This gets split out from the first guard. The reason is that sometimes a merge of two places can happen,
    // when the primary histogram didn't exist yet. For example, no checkout was ever recorded in the primary place
    // so no checkout histogram had been created yet.
    var target = find(byAssociation: primaryId)
    if target == nil {
      let newHist = CircularHistogram(units: with.units)
      histograms[withId] = newHist
      target = newHist
    }
    guard let primary = target else { return }

    if with.itemCount == 0 {
      histograms.removeValue(forKey: withId)
      return
    }

    histograms.removeValue(forKey: withId)
    histograms.removeValue(forKey: primaryId)
    histograms[withId] = CircularHistogram.merge(primary, with)
  }

  // Removes an instance of a sketch.
  //
  // - Parameters:
  //   - byAssociation: Association identifier of Histogram to remove
  //
  // - Returns: A tuple containing histogram sketch update and bin sketch update.
  mutating func remove(byAssociation association: String) {
    if let gone = histograms.filter({ $0.0 == association }).first {
      histograms.removeValue(forKey: gone.key)
    }
  }

  // Finds the histogram with the given id.
  //
  // - Parameters:
  //   - byAssociation: Association identifier of Histogram to find
  //
  // - Returns: The histogram if found.
  func find(byAssociation association: String) -> CircularHistogram? {
    return histograms.filter{ $0.0 == association }.first?.value
  }

}
