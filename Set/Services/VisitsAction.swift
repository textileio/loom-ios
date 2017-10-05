import Foundation

internal enum VisitsAction: CustomStringConvertible {
  case arrive(time: Date)
  case depart(arrivalTime: Date?, departureTime: Date)

  static let arriveValue = "arrive"
  static let departValue = "depart"

  var primaryTimestamp: Date {
    switch self {
    case .arrive(let time):
      return time
    case .depart(_, let departureTime):
      return departureTime
    }
  }

  var secondaryTimestamp: Date? {
    switch self {
    case .arrive:
      return nil
    case .depart(_, let departureTime):
      return departureTime
    }
  }

  var eventType: String {
    switch self {
    case .arrive:
      return VisitsAction.arriveValue
    case .depart:
      return VisitsAction.departValue
    }
  }

  var description: String {
    switch  self {
    case .arrive(let time):
      return "Arrive at \(Globals.dateFormatter.string(from: time))"
    case .depart(_, let time):
      return "Depart at \(Globals.dateFormatter.string(from: time))"
    }
  }
}
