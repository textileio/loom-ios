import Foundation
import RxSwift

internal protocol SetNetReducer {
  associatedtype T: Sketchable
  func reduce(feature: SetFeature) -> SketchUpdate<T>
}

extension SetNetReducer {
  func reduce(feature: SetFeature) -> Observable<SketchUpdate<T>> {
    return Observable.just(self.reduce(feature: feature))
  }
}

internal class AnySetNetReducer<T: Sketchable>: SetNetReducer {
  let _reduce: (SetFeature) -> SketchUpdate<T>

  init<U: SetNetReducer>(_ reducer: U) where U.T == T {
    _reduce = reducer.reduce
  }

  func reduce(feature: SetFeature) -> SketchUpdate<T> {
    return _reduce(feature)
  }
}
