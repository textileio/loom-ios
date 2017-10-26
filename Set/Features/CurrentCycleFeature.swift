import Foundation

internal final class CurrentCycleFeature: FeatureProducer {

  struct Value: CurrentCycleProvider {
    let cycle: CurrentCycle
    let start: Date
  }

  typealias T = Value

  let state: Variable<(Value, Feature)?> = Variable(nil)

  let name = "currentCycle"
  let header = ["likelihood"]

  func produce(input: FeatureProducerInput) -> (Value, Feature)? {
    guard let cycle = input.cycle else {
      return nil
    }
    var start: Date?
    if let currentPlace = input.place {
      start = currentPlace.start
    } else if let currentTrip = input.trip {
      start = currentTrip.start
    }
    let state: Value = Value(cycle: cycle, start: start ?? now)
    let vector: [Double] = [state.cycle.likelihood]

    return (
      state,
      toFeature(vector, date: input.date)
    )
  }
}
