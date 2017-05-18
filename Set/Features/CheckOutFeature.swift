import Foundation

struct CheckOutFeature: Feature {

  // Probability windows
  let probabilities: [Float]
  let breaks: [Double] = [0.0, 0.25, 1.0, 8.0, 16.0, 24.0]

  init(_ feature: Feature?) {
    var probabilities = Array.init(repeating: Float(0.0), count: self.breaks.count-1)
    guard let feature = feature else {
      self.probabilities = probabilities
      return
    }
    let placeFeature = feature as! PlaceFeature

    // Get the checkout histogram for this place
    if let checkOutHist = SetSDK.instance.checkOutSketch.find(byAssociation: placeFeature.id) {
      let input = SetSDK.instance.checkOutSketch.valueOf(placeFeature.date, withOffset: checkOutHist.offset)

      // Get the probability at each provided break
      var start = input
      for i in 0...breaks.count-2 {
        start += breaks[i] * 3600
        let window = (breaks[i+1] - breaks[i]) * 3600
        let probability = checkOutHist.probWindow(start,
                                                  withWindow: window,
                                                  isCentered: false,
                                                  withWrap: true,
                                                  withSpan: (0.0, 86400.0))
        probabilities[i] = Float(probability)
      }
    }

    self.probabilities = probabilities
  }

  func toVector() -> [Float] {
    return probabilities
  }
  
}
