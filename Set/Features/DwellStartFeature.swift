import Foundation
import RxSwift

/// Dwell start time
internal class DwellStartFeature: FeatureProducer, Consumer {
  typealias E = Date

  let state: Variable<Date?> = Variable(nil)
  let input: Variable<Dwell?> = Variable(nil)
  let output: Variable<Feature?> = Variable(nil)

  var name = "dwellStart"
  var header = Date.header

  func produce(atDate date: Date = now) -> (Date, Feature)? {
    guard
      let input = input.value,
      let start = input.start
      else { return nil }
    let vector: [Double] = start.encode().map { Double($0) }

    return (
      start,
      Feature(name: name, created: now, header: header, vector: vector, version: version, association: input.id)
    )
  }

}
