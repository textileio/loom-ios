import Foundation
import RxSwift

internal protocol NeuralNetReducer {
  associatedtype T: Sketchable
  func reduce(feature: Feature) -> SketchUpdate<T>
}

extension NeuralNetReducer {
  func reduce(feature: Feature) -> Observable<SketchUpdate<T>> {
    return Observable.just(self.reduce(feature: feature))
  }
}

internal class AnyNeuralNetReducer<T: Sketchable>: NeuralNetReducer {
  let _reduce: (Feature) -> SketchUpdate<T>

  init<U: NeuralNetReducer>(_ reducer: U) where U.T == T {
    _reduce = reducer.reduce
  }

  func reduce(feature: Feature) -> SketchUpdate<T> {
    return _reduce(feature)
  }
}
