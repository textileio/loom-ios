import RxSwift

extension ObservableType where Self.E == SketchUpdate<Place> {
  func syncChanges(to checkOutIn: SetCheckOutIn) -> Observable<Void> {
    return self
      .flatMap { placesSketchUpdate -> Observable<Void> in
        if let merged = placesSketchUpdate.merged.first {
          checkOutIn.handleMerge(merged)
        }
        if let added = placesSketchUpdate.added.first {
          let state = SetTransitionState(place: added)
          checkOutIn.add(state)
        }
        return Observable.just(())
      }
  }
}

extension ObservableType where Self.E == SetPoint {
  func triggerDeparture(in checkOutIn: SetCheckOutIn) -> Observable<Void> {
    return self
      .flatMap { _ in
        return Observable.just(checkOutIn.triggerDeparture())
      }
  }
}

extension ObservableType where Self.E == (SetTransitionState, SetTransitionState) {
  func beginState() -> Observable<SetTransitionState> {
    return self.map { $0.0 }
  }

  func endState() -> Observable<SetTransitionState> {
    return self.map { $0.1 }
  }
}
