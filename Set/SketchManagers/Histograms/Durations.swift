import Foundation
import RxSwift

/// Used for the argument type of Durations.add()
struct DurationsInput {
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
class Durations: Histograms {
  /// Collection of duration histograms
  var histograms: Set<Histogram>
  // The number of bins to seed at the start of a new histogram
  var seedBinCount: Int = 12*4
  // the Double stride between each seed bin
  var seedBinStride: Double = 15 * 60
  /**
   Initializes a new collection of durations histograms.

   - Parameters:
   - histograms: A set of histograms to seed with

   - Returns: A sketch of duration histograms.
   */
  init(histograms: Set<Histogram> = []) {
    self.histograms = histograms
  }
  
  /**
   Adds an input to the sketch.

   - Parameters:
   - input: DurationsInput

   - Returns: A tuple containing histogram sketch update and bin sketch update.
   */
  func add(_ input: DurationsInput) -> (SketchUpdate<Histogram>, SketchUpdate<Bin>) {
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
    var mergedBinUpdates =  SketchUpdate<Bin>()
    mergedBinUpdates = SketchUpdate.merge(binUpdates)
    return (update.distinct(), mergedBinUpdates.distinct())
  }

}
