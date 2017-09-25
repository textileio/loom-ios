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

  func input(_ driver: Variable<I?>, disposedBy: DisposeBag) -> Self {
    driver.asObservable()
      .map { [weak self] driver -> E? in
        guard let `self` = self, let driver = driver else {
          return nil
        }
        return self.produce(input: driver)
      }
      .bind(to: state)
      .disposed(by: disposedBy)
    return self
  }

  func input(_ driver: Variable<I>, disposedBy: DisposeBag) -> Self {
    driver.asObservable()
      .map { [weak self] driver -> E? in
        guard let `self` = self else {
          return nil
        }
        return self.produce(input: driver)
      }
      .bind(to: state)
      .disposed(by: disposedBy)
    return self
  }
}
