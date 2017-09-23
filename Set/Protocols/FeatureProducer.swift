import Foundation
import RxSwift

internal protocol FeatureConfiguration {
  var name: String { get }
  var header: [String] { get }
  var version: Int { get }
}

extension FeatureConfiguration {
  var version: Int { return 1 }
  var length: Int {
    return header.count
  }
}

internal protocol FeatureProducer: Producer, FeatureConfiguration {
  associatedtype T
  typealias E = (T, Feature)
  typealias I = FeatureProducerInput
}

extension FeatureProducer where E == (T, Feature) {

  func value() -> Observable<T?> {
    return state.asObservable()
      .map { value in
        return value?.0
      }
  }

  func feature() -> Observable<Feature?> {
    return state.asObservable()
      .map { value in
        return value?.1
      }
  }

  func toFeature(_ vector: [Double], date: Date, association: String? = nil, tickId: String) -> Feature {
    return Feature(name: name, created: date, header: header, vector: vector, version: version, association: association, tickId: tickId)
  }
}

internal protocol SketchFeatureProducer: FeatureProducer {
  associatedtype S: Sketch
  var source: S { get }
  init(source: S)
}

internal protocol SketchSketchFeatureProducer: FeatureProducer {
  associatedtype S: SketchSketch
  var source: S { get }
  init(source: S)
}
