import Foundation
import RxSwift

/// Relative frequency of occurrences at a given place for each 3-hour windows of a day
internal class DaytimeOccurrenceProportionFeature: FeatureProducer, Consumer {

  enum DaytimeOccurrenceBin: TimeInterval, CustomStringConvertible {
    case first = 0
    case second = 10800
    case third = 21600
    case fourth = 32400
    case fifth = 43200
    case sixth = 54000
    case seventh = 64800
    case eighth = 75600

    static var all: [DaytimeOccurrenceBin] {
      return [.first, .second, .third, .fourth, .fifth, .sixth, .seventh, .eighth]
    }

    static var window: TimeInterval {
      return 10800
    }

    public var description: String {
      switch self {
      case .first:
        return "first"
      case .second:
        return "second"
      case .third:
        return "third"
      case .fourth:
        return "fourth"
      case .fifth:
        return "fifth"
      case .sixth:
        return "sixth"
      case .seventh:
        return "seventh"
      case .eighth:
        return "eighth"
      }
    }
  }

  typealias E = DaytimeOccurrenceBin
  typealias I = Dwell

  let state: Variable<DaytimeOccurrenceBin?> = Variable(nil)
  let input: Variable<Dwell?> = Variable(nil)
  let output: Variable<Feature?> = Variable(nil)

  var name = "daytimeOccurrenceProportion"
  var header = DaytimeOccurrenceBin.all.map { $0.description }

  func produce(atDate date: Date = now) -> (DaytimeOccurrenceBin, Feature)? {
    let bins: [DaytimeOccurrenceBin] = DaytimeOccurrenceBin.all
    guard
      let input = input.value,
      let daytime = SetSDK.instance.occurrencesSketch.find(byAssociation: input.id),
      let first = bins.first,
      let last = bins.last
      else { return nil }

    let span: (Double, Double) = (first.rawValue, last.rawValue)
    let vector: [Double] = bins.map { bin in
      return daytime.probWindow(bin.rawValue,
                                withWindow: DaytimeOccurrenceBin.window,
                                isCentered: false,
                                withWrap: false,
                                withSpan: span)
    }

    guard let maxProbability = vector.max(),
          let maxProbabilityIndex = vector.index(of: maxProbability),
          let state = bins[safe: maxProbabilityIndex]
      else { return nil }

    return (
      state,
      Feature(name: name, created: now, header: header, vector: vector, version: version, association: input.id)
    )
  }

}
