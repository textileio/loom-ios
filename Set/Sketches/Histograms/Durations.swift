import Foundation
import RealmSwift
import RxSwift
import RxRealm
import Sketches

/// Used for the argument type of Durations.add()
struct DurationsInput {
  let id: String
  let duration: Double

  init(id: String, duration: Double) {
    self.id = id // this will be added transition id from a transition's update
    self.duration = duration // this will be state's end - start
  }
}

/// Sketch of duration histograms for each state
class Durations: Histograms {
  /// String identifier
  var id: String
  /// Collection of duration histograms
  var histograms: Set<Histogram>
  /// Realm mapper
  var mapper: RealmMapper

  /// For Hashable
  var hashValue: Int {
    return id.hashValue
  }

  /**
   Initializes a new collection of durations histograms.

   - Parameters:
   - mapper: Realm mapper
   - histograms: A set of histograms to seed with

   - Returns: A sketch of duration histograms.
   */
  init(mapper: RealmMapper, histograms: Set<Histogram> = []) {
    self.id = UUID().uuidString
    self.mapper = mapper
    self.histograms = histograms
  }

  /**
   Adds an input to the sketch.

   - Parameters:
   - input: DurationsInput

   - Returns: A histogram sketch update.
   */
  func add(_ input: DurationsInput) -> SketchUpdate<Histogram> {
    var update = SketchUpdate<Histogram>()

    let newHistogram = Histogram(id: input.id)
    mapper.write(newHistogram.add(input.duration), from: RealmMapper.from)
    histograms.insert(newHistogram)
    update.added = newHistogram

    return update
  }

}

// MARK: Hashable

/// Hashable: Equal operator
func == (lhs: Durations, rhs: Durations) -> Bool {
  return lhs.id == rhs.id
}

/// Hashable: Not-equal operator
func != (lhs: Durations, rhs: Durations) -> Bool {
  return !(lhs.id == rhs.id)
}
