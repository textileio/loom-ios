import Foundation
import RxSwift

/// Relative frequency of occurrences at a given place for each day of the week
internal final class WeekdayOccurrenceProportionFeature: SketchSketchFeatureProducer {

  enum WeekdayOccurrenceBin: String {
    case sunday
    case monday
    case tuesday
    case wednesday
    case thursday
    case friday
    case saturday

    static var all: [WeekdayOccurrenceBin] {
      return [.sunday, .monday, .tuesday, .wednesday, .thursday, .friday, .saturday]
    }
  }

  typealias T = WeekdayOccurrenceBin
  typealias S = Occurrences
  let source: Occurrences

  let state: Variable<(WeekdayOccurrenceBin, Feature)?> = Variable(nil)
  var tickId: String?

  let name = "weekdayOccurrenceProportion"
  let header = WeekdayOccurrenceBin.all.map { $0.rawValue }

  init(source: Occurrences) {
    self.source = source
  }

  func produce(input: FeatureProducerInput) -> (WeekdayOccurrenceBin, Feature)? {
    guard
      let place = input.place,
      let histogram = source.find(byAssociation: place.id)
      else { return nil }

    var counts: [Double] = Array.init(repeating: 0.0, count: WeekdayOccurrenceBin.all.count)
    for bin in histogram.bins where bin.center <= 7.0 {
      counts[Int(bin.center) - 1] += Double(bin.count)
    }
    let total: Double = counts.reduce(0) { $0 + $1 }
    let vector: [Double] = counts.map { $0 / total }

    guard let max = vector.max(),
          let maxIndex = vector.index(of: max),
          let state = WeekdayOccurrenceBin.all[safe: maxIndex]
      else { return nil }

    return (
      state,
      toFeature(vector, date: input.date, association: place.id, tickId: input.tickId)
    )
  }

}
