extension ObservableType where Self.E == HomeWorkFF2BinNeuralNet.E? {
  func updateSketch(labels sketch: Labels, instance: SetSDK = SetSDK.instance) -> Observable<(SketchUpdate<Label>)> {
    return self
      .map { state -> SketchUpdate<Label>? in
        guard let state = state, (state.0.isHome || state.0.isWork) else {
          return nil
        }
        let labelText: String = state.0.isHome ? "home" : "work"
        let vectorPosition: Int = state.0.isHome ? 0 : 1
        if let label = sketch.find(byText: labelText).first {
          guard label.association != state.0.place.id else {
            return nil
          }

          let featureState: FeatureState = FeatureState(instance: instance)
          let net: HomeWorkFF2BinNeuralNet = HomeWorkFF2BinNeuralNet()
          net.initialize(with: featureState, disposedBy: instance.disposeBag)

          let place: CurrentPlace = CurrentPlace(id: label.association, start: now)
          let input: FeatureProducerInput = FeatureProducerInput(date: now, tickId: UUID().uuidString, place: place)
          featureState.update(input: input)

          if let oldState = net.state.value, (oldState.0.isHome && state.0.isHome) || (oldState.0.isWork && state.0.isWork) {
            // A sigmoid function decay from 0->360 days, 15% decay by 360 days of inactivity
            // https://imgur.com/a/cF7lV
            let halfLife: Double = 360.0
            let daysOld: Double = now.timeIntervalSince(label.updated) / (3600 * 24.0)
            let xShift: Double = 12 * (daysOld / (2*halfLife))
            let sigmoidF: Double = daysOld > halfLife ? 0.5 : 1 - (1 / (1 + exp(-(xShift - 6))))

            if oldState.1.vector[vectorPosition] * sigmoidF > state.1.vector[vectorPosition] {
              return nil
            }
          }
        }
        return sketch.add(text: labelText, id: state.0.place.id, unique: true)
      }
      .filter { $0 != nil }.map { $0! }
  }
}
