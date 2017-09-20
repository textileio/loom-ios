import Foundation
import RxSwift

internal final class OnTripContext: ContextProducer {
  typealias E = TripContextState
  typealias T = TripTimeNormality

  let state: Variable<TripContextState?> = Variable(nil)

  let name: String = "trip"

  func reduce(input: (TripTimeNormality, Feature)) -> Bool {
    return true
  }
}
