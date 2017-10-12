import Foundation

extension TimeInterval {

  // One hour in seconds
  static var oneHour: TimeInterval {
    return 3_600
  }

  // One day in seconds
  static var oneDay: TimeInterval {
    return oneHour * 24 // 86_400
  }
}
