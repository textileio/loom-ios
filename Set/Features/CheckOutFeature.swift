import Foundation

struct CheckOutFeature: Feature {

  // Probability windows
  let probabilities: [Double]
  let breaks: [Double] = [0.0, 0.25, 1.0, 8.0, 16.0, 24.0]

  init(_ feature: Feature?) {
    var probabilities = Array.init(repeating: 0.0, count: self.breaks.count-1)
    guard let feature = feature else {
      self.probabilities = probabilities
      return
    }
    let placeFeature = feature as! PlaceFeature

    // Get the checkout histogram for this place
    if let checkOutHist = SetSDK.instance.checkOutSketch.find(byAssociation: placeFeature.id) {
      let date = Date(timeIntervalSince1970: placeFeature.timestamp)
      let input = SetSDK.instance.checkOutSketch.valueOf(date, withOffset: checkOutHist.offset)

      // Get the probability at each provided break
      var start = input
      for i in 0...breaks.count-2 {
        start += breaks[i] * 3600
        let window = (breaks[i+1] - breaks[i]) * 3600
        let probability = checkOutHist.probWindow(start, withWindow: window, isCentered: false, withWrap: false)
        probabilities[i] = probability
      }
    }

    self.probabilities = probabilities
  }

  func toVector() -> [Any] {
    return probabilities
  }
  
}
