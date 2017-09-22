import RxSwift

extension ObservableType where Self.E == HomeWorkFF2BinNeuralNet.E? {
  func updateSketch(labels sketch: Labels, instance: SetSDK = SetSDK.instance) -> Observable<(SketchUpdate<Label>)> {
    return self
      .map { state -> SketchUpdate<Label>? in
        guard let state = state, state.0.isHome else {
          return nil
        }

        if let home = sketch.find(byText: "home").first {
          guard home.id != state.0.place.id else {
            return nil
          }

          let featureState: FeatureState = FeatureState(instance: instance)
          let net: HomeWorkFF2BinNeuralNet = HomeWorkFF2BinNeuralNet()
            .input(featureState.dwellStart.value(),
                   features:
                   featureState.rankTotalDurationPercentile.feature(),
                   featureState.placeRankOutboundTransitionsPercentile.feature(),
                   featureState.placeRankInboundTransitionsPercentile.feature(),
                   featureState.weekdayOccurrenceProportion.feature(),
                   featureState.daytimeOccurrenceProportion.feature(),
                   featureState.medianDwellTime.feature(),
                   disposedBy: instance.disposeBag)

          let place: CurrentPlace = CurrentPlace(id: home.id, start: now)
          let input: FeatureProducerInput = FeatureProducerInput(date: now, tickId: UUID().uuidString, place: place)
          featureState.update(input: input)

          if let oldState = net.state.value,
             oldState.0.isHome,
             oldState.1.vector[0] > state.1.vector[0] {
            return nil
          }
        }
        return sketch.add(text: "home", id: state.0.place.id, unique: true)
      }
      .filter { $0 != nil }.map { $0! }
  }
}
