import Foundation

internal final class WorkCycleFeature: FeatureProducer {
  typealias T = CurrentCycle

  let state: Variable<(CurrentCycle, Feature)?> = Variable(nil)

  let name = "workCycle"
  let header = ["likelihood"]

  func produce(input: FeatureProducerInput) -> (CurrentCycle, Feature)? {
    guard let state = input.workCycle else {
      return nil
    }
    let vector: [Double] = [state.likelihood]

    return (
      state,
      toFeature(vector, date: input.date)
    )
  }
}
