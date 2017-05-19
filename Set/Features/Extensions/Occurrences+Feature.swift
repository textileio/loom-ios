import Foundation
import RxSwift

extension Occurrences {

  func feature(breaks: [Double] = [0.0, 0.25, 1.0, 8.0, 16.0, 24.0]) -> Vector {

    var values = Array.init(repeating: Float(0.0), count: breaks.count-1)

    let currentStates = SetSDK.instance.checkOutIn.getCurrent()
    guard
      let state = currentStates.uncertain ?? currentStates.lastKnown,
      let stateId = state.id
      else { return values }

    if let hist = self.find(byAssociation: stateId) {
      let input = self.valueOf(state.end, withOffset: hist.offset)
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

  func feature() -> Observable<Vector> {
    return Observable.just(self.feature())
  }
  
}
