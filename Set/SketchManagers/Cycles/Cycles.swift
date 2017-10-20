import Foundation

internal final class Cycles: Sketch {

  /// String identifier
  var id: String
  /// For Hashable
  var hashValue: Int {
    return id.hashValue
  }

  /// Collection of Label
  var cycles: Set<Cycle>

  init(cycles: Set<Cycle> = []) {
    self.id = UUID().uuidString
    self.cycles = cycles
  }

  func add(_ input: Transition) -> SketchUpdate<Cycle> {
    var update = SketchUpdate<Cycle>()
    return update.distinct()
  }

  func merge(_ primaryId: String, withId: String) -> SketchUpdate<Cycle> {
    var update = SketchUpdate<Cycle>()
    return update.distinct()
  }

  func remove(byAssociation association: String) -> SketchUpdate<Cycle> {
    var update = SketchUpdate<Cycle>()
    return update.distinct()
  }

  func find(byAssociation association: String) -> [Cycle] {
    return cycles.filter{ $0.transitionIds.contains(association) }
  }
}

// MARK: Hashable

/// Hashable: Equal operator
func == (lhs: Cycles, rhs: Cycles) -> Bool {
  return lhs.id == rhs.id
}

/// Hashable: Not-equal operator
func != (lhs: Cycles, rhs: Cycles) -> Bool {
  return !(lhs.id == rhs.id)
}

