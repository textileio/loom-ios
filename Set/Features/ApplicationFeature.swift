import Foundation
import UIKit

/// 1-hot encoded UIApplicationState
internal final class ApplicationFeature: FeatureProducer {
  typealias T = UIApplicationState

  let state: Variable<(UIApplicationState, Feature)?> = Variable(nil)

  let name = "application"
  let header = UIApplicationState.header

  func produce(input: FeatureProducerInput) -> (UIApplicationState, Feature)? {
    guard let state: UIApplicationState = input.applicationState?.value else {
      return nil
    }
    let vector: [Double] = state.encode()

    return (
      state,
      toFeature(vector, date: input.date)
    )
  }
}
