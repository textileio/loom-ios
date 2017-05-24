import Foundation

extension Occurrences {

  func encode(forStateId id: String, atDate date: Date, bins: [Double]) -> ([Double],[Double]) {
    var values = Array.init(repeating: 0.0, count: bins.count-1)
    var results = Array.init(repeating: 0.0, count: bins.count-1)

    if let hist = self.find(byAssociation: id) {
      let input = self.valueOf(date, withOffset: hist.offset)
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
    }

    return (values, results)
  }

}
