import Foundation

extension Durations {

  internal enum BinBoundary: Double, CustomStringConvertible {
    case zero = 0
    case fifteenMinutes = 900
    case oneHour = 3600
    case eightHours = 28800
    case sixteenHours = 57600
    case oneDay = 86400

    static var all: [BinBoundary] {
      return [.zero, .fifteenMinutes, .oneHour, .eightHours, .sixteenHours, .oneDay]
    }

    public var description: String {
      switch self {
      case .zero:
        return "zero"
      case .fifteenMinutes:
        return "fifteenMinutes"
      case .oneHour:
        return "oneHour"
      case .eightHours:
        return "eightHours"
      case .sixteenHours:
        return "sixteenHours"
      case .oneDay:
        return "oneDay"
      }
    }
  }

  /// Compute duration probabilities for a given id using the specified duration bins starting at the current duration.
  /// This will produce a tuple of arrays with the first representing duration bins, and the second representing
  /// probabilities of a user dwelling at id for a duration + bin[i] (i < bins.count) length of time.
  func encode(id: String, duration: Double, boundaries: [BinBoundary]) -> ([Double], [Double])? {
    var values = Array.init(repeating: 0.0, count: boundaries.count)
    var results = Array.init(repeating: -0.5, count: boundaries.count)
    guard let hist = self.find(byAssociation: id) else { return nil }

    var left: Double = 0.0
    for i in 1..<boundaries.count {
      let window: Double = duration + boundaries[i].rawValue
      let probability: Double = hist.probWindow(left, withWindow: window, isCentered: false, withWrap: false, withSpan: (0.0, hist.domainMax))
      values[i-1] = window
      results[i-1] = probability
      left = boundaries[i].rawValue.nextUp
    }

    // Add the last bin for > 1 day
    let window: Double = hist.domainMax - duration
    let probability: Double = hist.probWindow(left, withWindow: window, isCentered: false, withWrap: false, withSpan: (0.0, hist.domainMax))
    values[values.count - 1] = window // TODO: Do we really want to return the 'exact' window?
    results[results.count - 1] = probability

    return (values, results)
  }

  /// Compute median dwell time for a given id, and uses this to compute the fraction of the day that this dwell
  /// time encompasses. This is used primarily as an input to other Features.
  func median(id: String) -> (Double, Double)? {
    guard
      let hist = self.find(byAssociation: id),
      let median = hist.median
      else { return nil }
    let boundary: Double = 86400
    let fraction = median > boundary ? 1.0 : median / boundary
    return (median, fraction)
  }

}
