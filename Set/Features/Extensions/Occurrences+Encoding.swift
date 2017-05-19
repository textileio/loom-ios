import Foundation

extension Occurrences {

  func encode(forStateId id: String,
              date: Date,
              breaks: [Double] = [0.0, 0.25, 1.0, 8.0, 16.0, 24.0]) -> [Float] {
    var values = Array.init(repeating: Float(0.0), count: breaks.count-1)

    if let hist = self.find(byAssociation: id) {
      let input = self.valueOf(date, withOffset: hist.offset)
      var start = input
      for i in 0..<breaks.count-1 {
        start += breaks[i] * 3600
        let window = (breaks[i+1] - breaks[i]) * 3600
        let probability = hist.probWindow(start,
                                          withWindow: window,
                                          isCentered: false,
                                          withWrap: true,
                                          withSpan: (0.0, 86400.0))
        values[i] = Float(probability)
      }
    }

    return values
  }

}
