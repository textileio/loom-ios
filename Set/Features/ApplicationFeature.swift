import UIKit

/// 1-hot encoded UIApplicationState
internal final class ApplicationFeature: FeatureProducer {
  typealias T = ApplicationState

  let state: Variable<(ApplicationState, Feature)?> = Variable(nil)

  let name = "application"
  let header = UIApplicationState.header

  func produce(input: FeatureProducerInput) -> (ApplicationState, Feature)? {
    guard let state: ApplicationState = input.applicationState else {
      return nil
    }
    let vector: [Double] = state.value.encode()

    return (
      state,
      toFeature(vector, date: input.date)
    )
  }
}
