import Foundation

extension Durations {

  func encode(forStateId id: String, currentDuration duration: Double, bins: [Double]) -> ([Double], [Double]) {
    var values = Array.init(repeating: 0.0, count: bins.count)
    var results = Array.init(repeating: -0.5, count: bins.count)

    if let hist = self.find(byAssociation: id) {
      for i in 0..<bins.count {
        values[i] = duration + bins[i]
        results[i] = 0.5 - hist.cdf(values[i])
      }
    }

    return (values, results)
  }

}
