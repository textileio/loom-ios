import Foundation

internal final class HomeCycleFeature: FeatureProducer {
  typealias T = CurrentCycle

  let state: Variable<(CurrentCycle, Feature)?> = Variable(nil)

  let name = "homeCycle"
  let header = ["likelihood"]

  func produce(input: FeatureProducerInput) -> (CurrentCycle, Feature)? {
    guard let state = input.homeCycle else {
      return nil
    }
    let vector: [Double] = [state.likelihood]

    return (
      state,
      toFeature(vector, date: input.date)
    )
  }
}
