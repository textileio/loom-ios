import Foundation

internal final class Cycles: Sketch {

  /// String identifier
  var id: String

  /// String identifier of Start/End place id
  var initialAssociation: String?

  /// For Hashable
  var hashValue: Int {
    return id.hashValue
  }

  /// Collection of Label
  var cycles: Set<Cycle>

  init(initialAssociation: String? = nil, cycles: Set<Cycle> = []) {
    self.id = UUID().uuidString
    self.initialAssociation = initialAssociation
    self.cycles = cycles
  }

  func setInitialAssociation(initialAssociation: String? = nil) {
    self.initialAssociation = initialAssociation

    // todo: remove any incomplete cycle if we are in the middle of one
  }

  func add(_ input: Transition) -> SketchUpdate<Cycle> {
    var update = SketchUpdate<Cycle>()
    guard let initialAssociation = initialAssociation else {
      return update
    }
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
    return cycles.filter{ $0.transitions.contains(association) }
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

