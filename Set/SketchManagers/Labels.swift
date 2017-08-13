import Foundation
import RxSwift

class Labels: Sketch {

  /// String identifier
  var id: String
  /// For Hashable
  var hashValue: Int {
    return id.hashValue
  }

  /// Collection of Label
  var labels: Set<Label>

  init(labels: Set<Label> = []) {
    self.id = UUID().uuidString
    self.labels = labels
  }

  func add(_ input: Label) -> SketchUpdate<Label> {
    // doesn't use normal default distinct value so as to conform to sketch protocol
    return add(input, distinct: false)
  }

  func add(_ input: Label, distinct: Bool) -> SketchUpdate<Label> {
    var update = SketchUpdate<Label>()

    if distinct == false && find(byLabel: input.label, byAssociation: input.association).first != nil {
      return update
    }

    let existing = find(byLabel: input.label)
    if distinct == true && existing.count > 0 {
      for exists in existing {
        labels.remove(exists)
        update.removed.insert(exists)
      }
    }

    update.added.insert(input)
    labels.insert(input)

    return update.distinct()
  }

  func merge(_ primaryId: String, withId: String) -> SketchUpdate<Label> {
    var update = SketchUpdate<Label>()

    for with in find(byAssociation: withId) {
      if let _ = find(byLabel: with.label, byAssociation: primaryId).first {
        // target already exists, so just drop the old one
        labels.remove(with)
        update.removed.insert(with)
      } else if let idx = labels.index(of: with){
        // target doesn't exist, so update the old one to be the target
        labels[idx].association = primaryId
        labels[idx].updated = Date()
        update.changed.insert(labels[idx])
      }
    }
    return update.distinct()
  }

  func remove(byAssociation association: String) -> SketchUpdate<Label> {
    var update = SketchUpdate<Label>()
    for gone in labels.filter({$0.association == association}) {
      labels.remove(gone)
      update.removed.insert(gone)
    }
    return update.distinct()
  }

  /**
   Finds the label with the given id.

   - Parameters:
   - byAssociation: Association identifier of Label to find

   - Returns: The Array of Label if found.
   */
  func find(byAssociation association: String) -> Array<Label> {
    return labels.filter{ $0.association == association }
  }

  func find(byLabel label: String) -> Array<Label> {
    return labels.filter{ $0.label == label }
  }

  func find(byLabel label: String, byAssociation association: String) -> Array<Label> {
    return labels.filter{ $0.label == label && $0.association == association }
  }
}

// MARK: Hashable

/// Hashable: Equal operator
func == (lhs: Labels, rhs: Labels) -> Bool {
  return lhs.id == rhs.id
}

/// Hashable: Not-equal operator
func != (lhs: Labels, rhs: Labels) -> Bool {
  return !(lhs.id == rhs.id)
}
