import Foundation
import RxSwift

internal protocol Blah {
  associatedtype O: State
  var coreFeatureTypes: [FeatureType] { get }
  var dynamicFeatureTypes: [(String, Int)] { get }
}

internal final class StationaryContext: Blah {
  typealias O = ContextState

  let name: String = "stationary"
  let state: Variable<ContextState?> = Variable(nil)

  func reduce(_ value: ActivityType) -> Bool {
    guard case .stationary = value else { return false }
    return true
  }

  func update(collection: FeatureCollection) -> ContextState {
    let start: Date = state.value?.bounds.rawBounds.start ?? now
    return ContextState(name: name, bounds: .current(start: start, end: nil), confidence: 1)
  }

//  func

}







//internal protocol Boom: AnyObject {
//  associatedtype S: State
//  associatedtype T
//
//  var name: String { get }
//  var state: Variable<S?> { get }
//  var disposeBag: DisposeBag { get }
//
//  func reduce(_ value: T) -> Bool
//  func update(_ start: Date) -> S
//}
//
//extension Boom {
//
//  func initialize(_ a: FeatureWrapper<T>) -> Self {
//    a.content
//      .asObservable()
//      .map { [weak self] content -> S? in
//        guard let `self` = self else { return nil }
//        guard let content = content, self.reduce(content) else { return nil }
//        let start: Date = self.state.value?.bounds.rawBounds.start ?? now
//        return self.update(start)
//      }
//      .share()
//      .subscribe(onNext: { state in
//        self.state.value = state
//      })
//      .disposed(by: disposeBag)
//    return self
//  }
//
////  func initialize(_ a: FeatureWrapper<T>) -> Self {
////    a.content
////      .asObservable()
////      .map { [weak self] content -> S? in
////        guard let `self` = self else { return nil }
////        guard let content = content, self.reduce(content) else { return nil }
////        let start: Date = self.state.value?.bounds.rawBounds.start ?? now
////        return self.update(start)
////      }
////      .share()
////      .subscribe(onNext: { state in
////        self.state.value = state
////      })
////      .disposed(by: disposeBag)
////    return self
////  }
//
//}
//
//internal final class StationaryContext: Boom {
//  typealias S = ContextState
//  typealias T = ActivityType
//
//  let name: String = "stationary"
//  let state: Variable<ContextState?> = Variable(nil)
//  let disposeBag = DisposeBag()
//
//  func reduce(_ value: ActivityType) -> Bool {
//    guard case .stationary = value else { return false }
//    return true
//  }
//
//  func update(_ start: Date) -> ContextState {
//    return ContextState(name: self.name, bounds: .current(start: start, end: nil), confidence: 1)
//  }
//
//}
//