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

  func add(text: String, id: String, unique: Bool) -> SketchUpdate<Label> {
    let input = Label(text: text, association: id)
    return add(input, unique: unique)
  }

  func add(_ input: Label) -> SketchUpdate<Label> {
    // doesn't use normal default unique value so as to conform to sketch protocol
    return add(input, unique: false)
  }

  func add(_ input: Label, unique: Bool) -> SketchUpdate<Label> {
    var update = SketchUpdate<Label>()

    if unique == false && find(byText: input.text, byAssociation: input.association).first != nil {
      return update
    }

    let existing = find(byText: input.text)
    if unique == true && existing.count > 0 {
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
      if let _ = find(byText: with.text, byAssociation: primaryId).first {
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

  func find(byText text: String) -> Array<Label> {
    return labels.filter{ $0.text == text }
  }

  func find(byText text: String, byAssociation association: String) -> Array<Label> {
    return labels.filter{ $0.text == text && $0.association == association }
  }


//  func associationAndType(byText text: String) -> (association: String, type: AnyClass.Type)? {
//    guard let exists = labels.filter({ $0.text == text }).first else { return nil }
//    guard let tag = exists.id.components(separatedBy: "+").first, tag == "wifi" else {
//      return (exists.id, WifiLocation.self)
//    }
//    return (exists.id, Cluster.self)
//  }

  func associationsAndTypes(byText text: String) -> Array<(label: Label, type: AnyClass.Type)> {
    return labels.filter({ $0.text == text }).map { exists in
      guard let tag = exists.id.components(separatedBy: "+").first, tag == "wifi" else {
        return (exists, WifiLocation.self)
      }
      return (exists, Cluster.self)
    }
  }

  func best(fromAssociation association: String) -> String {
    if let known = labels.filter({ $0.association == association }).first {
      return known.text
    }
    if let tag = association.components(separatedBy: "+").first, tag == "wifi" {
      let id = association.components(separatedBy: "+")[1] // remove the wifi
      return id.substring(to: id.index(id.startIndex, offsetBy: 4))
    }
    return association.substring(to: association.index(association.startIndex, offsetBy: 4))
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
