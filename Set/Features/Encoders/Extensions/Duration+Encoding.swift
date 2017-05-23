import Foundation

extension Durations {

  func encode(forStateId id: String,
              currentDuration duration: Double,
              breaks: [Double] = [0.0, 0.25, 1.0, 8.0, 16.0]) -> [Double] {
    var values = Array.init(repeating: -0.5, count: breaks.count-1)

    if let hist = self.find(byAssociation: id) {
      for i in 0..<breaks.count-1 {
        let input = duration + breaks[i] * 3600
        values[i] = 0.5 - hist.cdf(input)
      }
    }

    return values
  }

}
