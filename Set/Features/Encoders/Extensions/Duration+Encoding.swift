import Foundation

extension Durations {

  /// Compute duration probabilities for a given id using the specified duration bins starting at the current duration.
  /// This will produce a tuple of arrays with the first representing duration bins, and the second representing
  /// probabilities of a user dwelling at id for a duration + bin[i] (i < bins.count) length of time.
  func encode(id: String, duration: Double, bins: [Double]) -> ([Double], [Double])? {
    var values = Array.init(repeating: 0.0, count: bins.count)
    var results = Array.init(repeating: -0.5, count: bins.count)
    guard let hist = self.find(byAssociation: id) else { return nil }
    var left = 0.0
    for i in 0..<bins.count {
      values[i] = duration + bins[i]
      results[i] = 0.5 - hist.probWindow(left, withWindow: duration + bins[i], isCentered: false, withWrap: false, withSpan: (0.0, hist.domainMax))
      left = bins[i].nextUp
    }

    return (values, results)
  }

  /// Compute median dwell time for a given id, and use this to compute the fraction of the day that this dwell
  /// time encompasses. This is used primarily as an input to other SetFeatures.
  func median(id: String) -> ([Double], [Double])? {
    guard
      let hist = self.find(byAssociation: id),
      let median = hist.median
      else { return nil }
    let fraction = median > (3600 * 24.0) ? 1.0 : median / (3600 * 24.0)
    return ([median], [fraction])
  }

}
