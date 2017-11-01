import Foundation

extension Transitions {
  
  func match(conditions: [Condition], forAssociation association: String?, incoming: Bool = true) -> Bool {
    guard let association = association  else { return false }
    let visitationCount = incoming ? visitationCountTo(rightId: association) : visitationCountFrom(leftId: association)
    
    // TODO: Include past interval (consider internal <= 0 to be "all time")
    // #321
    for condition in conditions {
      switch condition {
      case let .lessThan(count, _):
        return visitationCount < count

      case let .lessThanOrEqualTo(count, _):
        return visitationCount <= count

      case let .equalTo(count, _):
        return visitationCount == count

      case let .greaterThanOrEqualTo(count, _):
        return visitationCount >= count

      case let .greaterThan(count, _):
        return visitationCount > count

      default:
        continue
      }
    }
    
    return true
  }
}

