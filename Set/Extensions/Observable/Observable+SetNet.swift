import Foundation
import RxSwift

extension ObservableType where Self.E == SetTransitionState {
  func validate(net: SetNet) -> Observable<Void> {
    return self
      .flatMap { state in
        return Observable.just(net.validate(value: state.duration, date: state.end, association: state.id))
      }
  }
}

extension ObservableType where Self.E == SketchUpdate<SetNetLog> {
  func reduce<T: Sketchable>(with reducer: AnySetNetReducer<T>) -> Observable<SketchUpdate<T>> {
    return self
      .flatMap { update -> Observable<SketchUpdate<T>> in
        guard
          let added = update.added.first,
          let output = added.output
          else { return Observable.empty() }
        return reducer.reduce(feature: output)
      }
  }
}
