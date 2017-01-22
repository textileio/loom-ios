import Foundation
import RxCocoa
import RxSwift
import RealmSwift
import Sketches

/// Used for the argument type of Durations.add()
struct DurationsInput {
  let update: SketchUpdate<Transition>
  let lastState: SetState?

  init(update: SketchUpdate<Transition>, lastState: SetState? = nil) {
    self.update = update
    self.lastState = lastState
  }
}

/// Sketch of duration histograms for each state
class Durations: Histograms {

  /// String identifier
  var id: String
  /// Collection of duration histograms
  var histograms: Set<Histogram>
  /// Realm realm
  var realm: Realm!
  /// Dispose bag
  var disposeBag: DisposeBag!

  /// For Hashable
  var hashValue: Int {
    return id.hashValue
  }

  /**
   Initializes a new collection of durations histograms.

   - Parameters:
   - histograms: A set of histograms to seed with
   - id: Optional string identifier

   - Returns: A sketch of duration histograms.
   */
  init(_ histograms: Set<Histogram> = [], realm: Realm) {
    self.id = UUID().uuidString
    self.histograms = histograms
    self.realm = realm
  }

  /**
   Handles a transitions sketch update.
   1) Creates a new histogram with a single occurence (duration) from the input's lastState
   2) Merges the two histograms corresponding to the two merged transitions

   - Parameters:
   - input: DurationsInput

   - Returns: A histogram sketch update.
   */
  func add(_ input: DurationsInput) -> SketchUpdate<Histogram> {
    var update = SketchUpdate<Histogram>()

    if let addedState = input.update.added, let lastState = input.lastState {
      let newHistogram = Histogram(id: addedState.id)
      let duration = lastState.end.timeIntervalSince1970 - lastState.start.timeIntervalSince1970
      _ = newHistogram.add(duration) // write these bin changes to realm
      histograms.insert(newHistogram)
      update.added = newHistogram
    }

    input.update.merged.forEach { mergedTransitions in
      if let primary = find(byId: mergedTransitions.0.id),
        let secondary = find(byId: mergedTransitions.1.id) {
        _ = merge(primary, with: secondary) // write these bin changes to realm
        update.merged.append((primary, secondary))
        update.changed.insert(primary)
        histograms.remove(secondary)
        update.removed.insert(secondary)
      }
    }

    return update.distinct()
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
