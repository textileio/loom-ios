import Foundation

/// Used for the argument type of Durations.add()
internal struct DurationsInput {
  let id: String
  let duration: Double?
  let type: Histogram.ContainerType

  init(id: String, duration: Double?, type: Histogram.ContainerType) {
    self.id = id // this will be added transition id from a transition's update
    self.duration = duration // this will be state's end - start
    self.type = type
  }
}

/// Sketch of duration histograms for each state
internal final class Durations: Histograms {
  typealias T = DurationsInput
  typealias C = Histogram
  typealias CC = Bin

  /// Optional DAO
  let realmMapper: RealmMapper?

  /// Container type
  let type: Histogram.ContainerType

  /// Collection of duration histograms
  var histograms: Set<Histogram> = []
  /**
   Initializes a new collection of durations histograms.

   - Parameters:
   - histograms: A set of histograms to seed with

   - Returns: A sketch of duration histograms.
   */
  init(realmMapper: RealmMapper? = nil, type: Histogram.ContainerType) {
    self.realmMapper = realmMapper
    self.type = type
    let histograms = realmMapper?.realm.objects(RealmHistogram.self)
      .filter("type == %@", type.rawValue)
      .map { Histogram(persisted: $0) } ?? []
    self.histograms = Set(histograms)
  }
  
  /**
   Adds an input to the sketch.

   - Parameters:
   - input: DurationsInput

   - Returns: A tuple containing histogram sketch update and bin sketch update.
   */
  func add(_ input: DurationsInput) {
    guard input.type == type else {
      return
    }
    var update = SketchUpdate<Histogram>()
    var binUpdates = [SketchUpdate<Bin>]()

    if let histogram = find(byAssociation: input.id) {
      update.changed.insert(histogram)
      if let duration = input.duration {
        binUpdates.append(histogram.add(duration))
      }
    } else {
      let histogram = Histogram(association: input.id, kmax: 2, isGrowable: true, type: input.type)
      histograms.insert(histogram)
      update.added.insert(histogram)
      if let duration = input.duration {
        binUpdates.append(histogram.add(duration))
      }
    }
    var mergedBinUpdates = SketchUpdate.merge(binUpdates)

    realmMapper?.write((update.distinct(), mergedBinUpdates.distinct()))
  }

  /**
   Get the rank total duration percentile for a given id. This is useful for getting a sense of which duration
   histogram represents the most time spent at a given location/id.

   - Parameters:
   - forId: The ID of the location/id

   - Returns: A Double representing the rank percentile.
   */
  public func rankTotalDurationPercentile(forId id: String, limitTo top: Int?) -> Double? {
    guard let target = find(byAssociation: id) else { return nil }
    // Crude estimate of the sum of the sum of values in all bins
    let targetSumDuration = target.bins.map { Double($0.count) * $0.center }.reduce(0, +)
    var countLower = 0
    for hist in histograms {
      let histSumDuration = hist.bins.map { Double($0.count) * $0.center }.reduce(0, +) // Same crude method
      if histSumDuration <= targetSumDuration {
        countLower += 1
      }
    }
    // pins the fraction to a stable denominator
    if let top = top {
      if countLower + top < histograms.count {
        return 0.0
      }
      return Double(countLower - (histograms.count - top)) / Double(top)
    }
    return Double(countLower) / Double(histograms.count)
  }

}
