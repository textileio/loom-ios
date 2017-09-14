import Foundation
import RxSwift

/// Categorical feature that encodes if user is in a weekend or no
internal class IsWeekendFeature: FeatureProducer {
  typealias E = Bool

  let state: Variable<Bool?> = Variable(nil)
  let output: Variable<Feature?> = Variable(nil)

  var name = "isWeekend"
  var header = ["weekend"]

  func produce(atDate date: Date = now) -> (Bool, Feature)? {

    guard
      let calendar = NSCalendar(calendarIdentifier: NSCalendar.Identifier.gregorian),
      let weekday = calendar.components([.weekday], from: date).weekday
      else { return nil }

    let state: Bool = weekday == 1 || weekday == 7
    let vector: [Double] = state.encode()

    return (
      state,
      Feature(name: name, created: now, header: header, vector: vector, version: version)
    )
  }

}
