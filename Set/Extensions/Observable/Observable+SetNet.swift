import RxSwift

extension ObservableType where Self.E == SetTransitionState {
  func correct(net: SetNet) -> Observable<([SetNetLog])> {
    return self
      .flatMap { state -> Observable<([SetNetLog])> in
        return net.correct(value: state.duration)
      }
      .share()
  }
}
