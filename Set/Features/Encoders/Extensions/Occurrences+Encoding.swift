import Foundation

extension Occurrences {

  /// Compute occurrence probabilities for a id for time offest bins as specified by bins using date at the start date.
  /// This will produce a tuple of arrays with the first representing time offset bins, and the second representing
  /// probabilities of a user being found at id within the window described by the time offset bins.
  func encode(id: String, date: Date, bins: [Double]) -> ([Double],[Double])? {
    var values = Array.init(repeating: 0.0, count: bins.count-1)
    var results = Array.init(repeating: 0.0, count: bins.count-1)

    guard let hist = self.find(byAssociation: id) else { return nil }
    let input = self.valueOf(date, inTimeZone: hist.timeZone)
    var start = input
    for i in 0..<bins.count-1 {
      start += bins[i]
      let window = bins[i+1] - bins[i]
      let probability = hist.probWindow(start,
                                        withWindow: window,
                                        isCentered: false,
                                        withWrap: true,
                                        withSpan: (0.0, 86400.0))
      values[i] = start
      results[i] = probability
    }

    return (values, results)
  }

}
