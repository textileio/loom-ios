import Foundation
import RxSwift

internal final class OnTripContext: ContextProducer {
  typealias E = TripContextState
  typealias T = DepartureNormalityFeature.Value

  let state: Variable<TripContextState?> = Variable(nil)

  let name: String = "trip"

  func reduce(input: (DepartureNormalityFeature.Value, Feature)) -> Bool {
    return true
  }
}
