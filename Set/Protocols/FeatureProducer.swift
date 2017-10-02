import Foundation

internal protocol FeatureConfiguration {
  var name: String { get }
  var header: [String] { get }
  var version: Int { get }
}

extension FeatureConfiguration {
  var version: Int { return 1 }
}

internal protocol FeatureProducer: StateProducer, FeatureConfiguration {
  associatedtype T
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
        return Feature.placeHolder(tickId: self?.tickId ?? UUID().uuidString)
      }
  }

  func toFeature(_ vector: [Double], header: [String]? = nil, date: Date, association: String? = nil) -> Feature {
    return Feature(name: name, created: date, header: header ?? self.header, vector: vector, version: version, association: association, tickId: self.tickId)
  }
}

extension FeatureProducer where E == (T, Feature), I == FeatureProducerInput {

  func input(_ input: Variable<FeatureProducerInput?>, disposedBy: DisposeBag) -> Self {
    input.asObservable()
      .do(onNext: { [weak self] input in
        guard let `self` = self, let input = input else {
          return
        }
        self.tickId = input.tickId
      })
      .map { [weak self] input -> (T, Feature)? in
        guard let input = input else {
          return nil
        }
        return self?.produce(input: input)
      }
      .bind(to: state)
      .disposed(by: disposedBy)
    return self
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
