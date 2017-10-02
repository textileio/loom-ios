import Foundation

internal final class OnTripContext: ContextProducer {
  typealias T = DepartureNormalityFeature.Value
  let state: Variable<TripContextState?> = Variable(nil)
  let name: String = "trip"

  func reduce(input: (DepartureNormalityFeature.Value, Feature)) -> Bool {
    return true
  }
}
