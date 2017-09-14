import Foundation
import RxSwift

/// Current time
internal class CurrentTimeFeature: FeatureProducer {
  typealias E = Date

  let state: Variable<Date?> = Variable(nil)
  let output: Variable<Feature?> = Variable(nil)

  var name = "currentTime"
  var header = Date.header

  func produce(atDate date: Date = now) -> (Date, Feature)? {
    let vector: [Double] = date.encode().map { Double($0) }

    return (
      date,
      Feature(name: name, created: now, header: header, vector: vector, version: version)
    )
  }

}
