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
  var tickId: String? { get set }
}

extension FeatureProducer where E == (T, Feature) {

  func value() -> Observable<T?> {
    return state.asObservable()
      .map { value in
        return value?.0
      }
  }

  func feature(require: Bool = true) -> Observable<Feature?> {
    return state.asObservable()
      .map { [weak self] value in
        if require || value?.1 != nil {
          return value?.1
        }
        guard let tickId = self?.tickId else {
          return nil
        }
        return Feature.placeHolder(tickId: tickId)
      }
  }

  func toFeature(_ vector: [Double], date: Date, association: String? = nil, tickId: String) -> Feature {
    self.tickId = tickId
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
