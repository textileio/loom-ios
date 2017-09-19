import Foundation
import RxSwift

internal protocol FeatureConfiguration {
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
  var feature: Feature? { get }
}

extension FeatureProducer where E == (T, Feature) {

  var feature: Feature? {
    return state.value?.1
  }

  func toFeature(_ vector: [Double], date: Date, association: String? = nil) -> Feature {
    return Feature(name: name, created: date, header: header, vector: vector, version: version, association: association)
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

//internal protocol FeatureConsumer: FeatureProvider, AnyObject {
//  var disposeBag: DisposeBag { get }
//  func consume(_ collection: FeatureCollection)
//}
//
//extension FeatureConsumer {
//
//  func source(_ sources: Variable<Feature?>...) -> Self {
//    Observable.combineLatest(
//        sources.map { $0.asObservable() }
//      )
//      .map { features -> FeatureCollection? in
//        let filtered: [Feature] = features.flatMap { $0 }
//        guard features.count == filtered.count else { return nil }
//        return FeatureCollection(features: filtered)
//      }
//      .filter { $0 != nil }
//      .map { $0! }
//      .subscribe(onNext: { [weak self] collection in
//        guard let `self` = self else { return }
//        self.consume(collection)
//      })
//      .disposed(by: disposeBag)
//
//    return self
//  }
//
//}
