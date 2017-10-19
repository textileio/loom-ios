import Foundation

extension Occurrences {

  func match(conditions: [Condition], forAssociation association: String?) -> Bool {
    var histogram: Histogram?
    if let association = association {
      histogram = find(byAssociation: association)
    }

    // TODO: Include past interval (consider internal <= 0 to be "all time")
    // #321
    for condition in conditions {
      switch condition {
      case let .lessThan(count, _):
        guard let histogram = histogram, histogram.count < count else {
          return false
        }

      case let .lessThanOrEqualTo(count, _):
        guard let histogram = histogram, histogram.count <= count else {
          return false
        }

      case let .equalTo(count, _):
        guard let histogram = histogram, histogram.count == count else {
          return false
        }

      case let .greaterThanOrEqualTo(count, _):
        guard let histogram = histogram, histogram.count >= count else {
          return false
        }

      case let .greaterThan(count, _):
        guard let histogram = histogram, histogram.count > count else {
          return false
        }

      default:
        continue
      }
    }

    return true
  }
}
