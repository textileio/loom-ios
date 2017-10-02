import Foundation
import RxSwift

/// Relative frequency of occurrences at a given place for each 3-hour windows of a day
internal final class DaytimeOccurrenceProportionFeature: SketchSketchFeatureProducer {

  enum Value: TimeInterval, CustomStringConvertible {
    case first = 0
    case second = 10800
    case third = 21600
    case fourth = 32400
    case fifth = 43200
    case sixth = 54000
    case seventh = 64800
    case eighth = 75600

    static var all: [Value] {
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

  typealias T = Value
  typealias S = Occurrences
  let source: Occurrences

  let state: Variable<(Value, Feature)?> = Variable(nil)
  var tickId: String?

  let name = "daytimeOccurrenceProportion"
  let header = Value.all.map { $0.description }

  init(source: Occurrences) {
    self.source = source
  }

  func produce(input: FeatureProducerInput) -> (Value, Feature)? {
    let bins: [Value] = Value.all
    guard
      let place = input.place,
      let histogram = source.find(byAssociation: place.id),
      let first = bins.first,
      let last = bins.last
      else { return nil }

    let span: (Double, Double) = (first.rawValue, last.rawValue)
    let vector: [Double] = bins.map { bin in
      return histogram.probWindow(bin.rawValue,
                                  withWindow: Value.window,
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
      toFeature(vector, date: input.date, association: place.id, tickId: input.tickId)
    )
  }

}
