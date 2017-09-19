import Foundation
import RxSwift
import UIKit

/// 1-hot encoded UIApplicationState
internal final class ApplicationFeature: FeatureProducer {
  typealias T = UIApplicationState

  let state: Variable<(UIApplicationState, Feature)?> = Variable(nil)

  var name = "application"
  var header = UIApplicationState.header

  func produce(input: FeatureProducerInput) -> (UIApplicationState, Feature)? {
    let state: UIApplicationState = UIApplication.shared.applicationState
    let vector: [Double] = state.encode()

    return (
      state,
      toFeature(vector, date: input.date)
    )
  }

}
