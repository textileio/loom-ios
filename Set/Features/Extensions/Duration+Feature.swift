import Foundation
import RxSwift

extension Durations {

  func feature(breaks: [Double] = [0.0, 0.25, 1.0, 8.0, 16.0]) -> Vector {

    var values = Array.init(repeating: Float(0.0), count: breaks.count-1)

    let currentStates = SetSDK.instance.checkOutIn.getCurrent()
    guard
      let state = currentStates.uncertain ?? currentStates.lastKnown,
      let stateId = state.id
      else { return values }

    if let hist = self.find(byAssociation: stateId) {
      for i in 0..<breaks.count {
        let input = state.duration + breaks[i] * 3600
        values[i] = Float(0.5 - hist.cdf(input))
      }
    }

    return values
  }

  func feature() -> Observable<Vector> {
    return Observable.just(self.feature())
  }

}
