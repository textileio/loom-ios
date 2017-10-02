import Foundation
import RxSwift

internal protocol Producer: class {
  associatedtype E
  associatedtype I
  var name: String { get }
  var state: Variable<E?> { get }
  func produce(input: I) -> E?
}

extension Producer {

  func input(_ input: Variable<I?>, disposedBy: DisposeBag) -> Self {
    input.asObservable()
      .map { [weak self] input -> E? in
        guard let `self` = self, let input = input else {
          return nil
        }
        return self.produce(input: input)
      }
      .bind(to: state)
      .disposed(by: disposedBy)
    return self
  }

  func input(_ input: Variable<I>, disposedBy: DisposeBag) -> Self {
    input.asObservable()
      .map { [weak self] input -> E? in
        guard let `self` = self else {
          return nil
        }
        return self.produce(input: input)
      }
      .bind(to: state)
      .disposed(by: disposedBy)
    return self
  }
}
