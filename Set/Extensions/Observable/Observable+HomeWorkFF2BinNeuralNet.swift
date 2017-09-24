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
          net.initialize(with: featureState, disposedBy: instance.disposeBag)

          let place: CurrentPlace = CurrentPlace(id: home.id, start: now)
          let input: FeatureProducerInput = FeatureProducerInput(date: now, tickId: UUID().uuidString, place: place)
          featureState.update(input: input)

          if let oldState = net.state.value, oldState.0.isHome {
            // A sigmoid function decay from 0->360 days, 15% decay by 360 days of inactivity
            // https://imgur.com/a/cF7lV
            let halfLife: Double = 360.0
            let daysOld: Double = now.timeIntervalSince(home.updated) / (3600 * 24.0)
            let xShift: Double = 12 * (daysOld / (2*halfLife))
            let sigmoidF: Double = daysOld > halfLife ? 0.5 : 1 - (1 / (1 + exp(-(xShift - 6))))

            if oldState.1.vector[0] * sigmoidF > state.1.vector[0] {
              return nil
            }
          }
        }
        return sketch.add(text: "home", id: state.0.place.id, unique: true)
      }
      .filter { $0 != nil }.map { $0! }
  }
}
