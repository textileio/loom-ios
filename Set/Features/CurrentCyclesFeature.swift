import Foundation

internal final class CurrentCyclesFeature: FeatureProducer {

  struct Value {
    let homeCycle: CurrentCycle?
    let workCycle: CurrentCycle?
  }

  typealias T = Value

  let state: Variable<(Value, Feature)?> = Variable(nil)

  let name = "currentCycles"
  let header = ["fromHome", "fromWork"]

  func produce(input: FeatureProducerInput) -> (Value, Feature)? {
    let state: Value = Value(homeCycle: input.homeCycle, workCycle: input.workCycle)
    let vector: [Double] = [
      input.homeCycle?.likelihood ?? 0,
      input.workCycle?.likelihood ?? 0
    ]

    return (
      state,
      toFeature(vector, date: input.date)
    )
  }
}
