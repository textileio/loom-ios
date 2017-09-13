import Foundation
import RxSwift

internal protocol Producer {
  associatedtype E
  associatedtype O
  var state: Variable<E?> { get }
  var output: Variable<O?> { get }
  func produce(atDate date: Date) -> (E, O)?
}

extension Producer {
  func update(atDate date: Date) {
    guard let result = produce(atDate: date) else { return }
    state.value = result.0
    output.value = result.1
  }
}

internal protocol Consumer: AnyObject {
  associatedtype I
  var input: Variable<I?> { get }
  var disposeBag: DisposeBag { get }
}

extension Consumer {
  func source(_ source: Variable<I?>) -> Self {
    source.asObservable()
      .subscribe(onNext: { [weak self] next in
        guard let `self` = self else { return }
        self.input.value = next
      })
      .disposed(by: disposeBag)

    return self
  }
}

internal protocol FeatureProvider {
  var name: String { get }
  var header: [String] { get }
  var length: Int { get }
  var version: Int { get }
}

extension FeatureProvider {
  var version: Int { return 1 }
  var length: Int {
    return header.count
  }
}

internal protocol FeatureProducer: Producer, FeatureProvider {
  associatedtype O = Feature
}

internal protocol FeatureConsumer: FeatureProvider, AnyObject {
  var disposeBag: DisposeBag { get }
  func consume(_ collection: FeatureCollection)
}

extension FeatureConsumer {

  func source(_ sources: Variable<Feature?>...) -> Self {
    Observable.combineLatest(
        sources.map { $0.asObservable() }
      )
      .map { features -> FeatureCollection? in
        let filtered: [Feature] = features.flatMap { $0 }
        guard features.count == filtered.count else { return nil }
        return FeatureCollection(features: filtered)
      }
      .filter { $0 != nil }
      .map { $0! }
      .subscribe(onNext: { [weak self] collection in
        guard let `self` = self else { return }
        self.consume(collection)
      })
      .disposed(by: disposeBag)

    return self
  }

}
