import Foundation
import RxSwift

/// Part of day
internal class PartOfDayFeature: FeatureProducer {

  typealias E = PartOfDay

  let state: Variable<PartOfDay?> = Variable(nil)
  let output: Variable<Feature?> = Variable(nil)

  var name = "partOfDay"
  var header = PartOfDay.header

  func produce(atDate date: Date = now) -> (PartOfDay, Feature)? {
    guard
      let calendar = NSCalendar(calendarIdentifier: NSCalendar.Identifier.gregorian),
      let hour = calendar.components([.hour], from: date).hour
      else { return nil }

    let state: PartOfDay = PartOfDay.from(hour: hour)
    let vector: [Double] = state.encode()

    return (
      state,
      Feature(name: name, created: now, header: header, vector: vector, version: version)
    )
  }

}
