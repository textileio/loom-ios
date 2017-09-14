import Foundation
import RxSwift

/// Relative frequency of occurrences at a given place for each day of the week
internal class WeekdayOccurrenceProportionFeature: FeatureProducer, Consumer {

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

  typealias E = WeekdayOccurrenceBin
  typealias I = Dwell

  let state: Variable<WeekdayOccurrenceBin?> = Variable(nil)
  let input: Variable<Dwell?> = Variable(nil)
  let output: Variable<Feature?> = Variable(nil)

  var name = "weekdayOccurrenceProportion"
  var header = WeekdayOccurrenceBin.all.map { $0.rawValue }

  func produce(atDate date: Date = now) -> (WeekdayOccurrenceBin, Feature)? {
    guard
      let input = input.value,
      let histogram = SetSDK.instance.weekDaySketch.find(byAssociation: input.id)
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
      Feature(name: name, created: now, header: header, vector: vector, version: version, association: input.id)
    )
  }

}
