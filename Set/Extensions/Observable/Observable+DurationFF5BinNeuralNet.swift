import RxSwift

extension ObservableType where Self.E == GPSDwellSummary {
  func validate(net: DurationFF5BinNeuralNet) -> Observable<Void> {
    return self
      .flatMap { dwellSummary in
      return Observable.just(net.validate(with: dwellSummary.summary))
    }
  }
}
