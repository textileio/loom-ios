import Foundation

extension Occurrences {

  internal enum BinBoundary: Double, CustomStringConvertible {
    case zero = 0
    case fifteenMinutes = 900
    case oneHour = 3600
    case fourHours = 14400
    case eightHours = 28800
    case sixteenHours = 57600

    static var all: [BinBoundary] {
      return [.zero, .fifteenMinutes, .oneHour, .fourHours, .eightHours, .sixteenHours]
    }

    static var header: [String] {
      var result: [String] = []
      for i in 0..<BinBoundary.all.count-1 {
        result.append(BinBoundary.all[i].description + "-" + BinBoundary.all[i+1].description)
      }
      return result
    }

    public var description: String {
      switch self {
      case .zero:
        return "zero"
      case .fifteenMinutes:
        return "fifteenMinutes"
      case .oneHour:
        return "oneHour"
      case .fourHours:
        return "fourHours"
      case .eightHours:
        return "eightHours"
      case .sixteenHours:
        return "sixteenHours"
      }
    }
  }

  /// Compute occurrence probabilities for a id for time offest bins as specified by boundaries using date at the start date.
  /// This will produce a tuple of arrays with the first representing time offset bins, and the second representing
  /// probabilities of a user being found at id within the window described by the time offset bins.
  func encode(id: String, date: Date, boundaries: [BinBoundary]) -> ([Double], [Double])? {
    var values = Array.init(repeating: 0.0, count: boundaries.count-1)
    var results = Array.init(repeating: 0.0, count: boundaries.count-1)
    guard let hist = self.find(byAssociation: id),
          let first = boundaries.first,
          let last = boundaries.last
      else { return nil }

    //let span: (Double, Double) = (first.rawValue, last.rawValue)
    let span: (Double, Double) = (0, TimeInterval.oneDay) // Hard-coded to full 24hour span
    var start: Double = self.valueOf(date, inTimeZone: hist.timeZone)

    for i in 0..<boundaries.count-1 {
      start += boundaries[i].rawValue
      let window: Double = boundaries[i+1].rawValue - boundaries[i].rawValue
      let probability: Double = hist.probWindow(start,
                                                withWindow: window,
                                                isCentered: false,
                                                withWrap: true,
                                                withSpan: span)
      values[i] = start
      results[i] = probability
    }

    return (values, results)
  }

}
