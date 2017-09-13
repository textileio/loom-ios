import Foundation

extension ActivityType: CustomStringConvertible, EncodableEnum {
  public var description: String {
    switch self {
    case .unknown:
      return "unknown"
    case .stationary:
      return "stationary"
    case .walking:
      return "walking"
    case .running:
      return "running"
    case .automotive:
      return "automotive"
    case .cycling:
      return "cycling"
    }
  }
  static var header: [String] {
    return [
      ActivityType.stationary.description,
      ActivityType.walking.description,
      ActivityType.running.description,
      ActivityType.automotive.description,
      ActivityType.cycling.description
    ]
  }
  var value: Int { return self.rawValue }
}
