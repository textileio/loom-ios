import Foundation

extension Occurrences {

  func match(conditions: [Condition], forAssociation association: String?) -> Bool {
    guard let association = association,
          let checkIns = find(byAssociation: association) else {
      return false
    }

    // TODO: Include past interval
    for condition in conditions {
      switch condition {
      case let .lessThan(count, _):
        guard checkIns.count < count else {
          return false
        }

      case let .lessThanOrEqualTo(count, _):
        guard checkIns.count <= count else {
          return false
        }

      case let .equalTo(count, _):
        guard checkIns.count == count else {
          return false
        }

      case let .greaterThanOrEqualTo(count, _):
        guard checkIns.count >= count else {
          return false
        }

      case let .greaterThan(count, _):
        guard checkIns.count > count else {
          return false
        }

      default:
        continue
      }
    }

    return true
  }
}
