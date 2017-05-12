import RxSwift

extension ObservableType where Self.E == (SetTransitionState, SetTransitionState) {
  func beginState() -> Observable<SetTransitionState> {
    return self.map { $0.0 }
  }

  func endState() -> Observable<SetTransitionState> {
    return self.map { $0.1 }
  }
}
