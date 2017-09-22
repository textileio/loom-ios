import Foundation
import RxSwift

/// Part of day
internal final class PartOfDayFeature: FeatureProducer {
  typealias T = PartOfDay

  let state: Variable<(PartOfDay, Feature)?> = Variable(nil)

  let name = "partOfDay"
  let header = PartOfDay.header

  func produce(input: FeatureProducerInput) -> (PartOfDay, Feature)? {
    guard
      let calendar = NSCalendar(calendarIdentifier: NSCalendar.Identifier.gregorian),
      let hour = calendar.components([.hour], from: input.date).hour
      else { return nil }

    let state: PartOfDay = PartOfDay.from(hour: hour)
    let vector: [Double] = state.encode()

    return (
      state,
      toFeature(vector, date: input.date)
    )
  }

}
