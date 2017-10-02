import Foundation
import RxSwift

/// Categorical feature that encodes if user is in a weekend or no
internal final class IsWeekendFeature: FeatureProducer {
  typealias T = Bool

  let state: Variable<(Bool, Feature)?> = Variable(nil)
  var tickId: String?

  let name = "isWeekend"
  let header = ["weekend"]

  func produce(input: FeatureProducerInput) -> (Bool, Feature)? {
    guard
      let calendar = NSCalendar(calendarIdentifier: NSCalendar.Identifier.gregorian),
      let weekday = calendar.components([.weekday], from: input.date).weekday
      else { return nil }

    let state: Bool = weekday == 1 || weekday == 7
    let vector: [Double] = state.encode()

    return (
      state,
      toFeature(vector, date: input.date, tickId: input.tickId)
    )
  }

}
