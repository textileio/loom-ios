import Foundation

internal extension SetSDK {

  func updateHomeLabel(fromState state: (HomeWorkFF2BinNeuralNet.Value, Feature)?) {
    guard let state = state,
          let labelText = state.0.text,
          case .home(let home) = state.0 else {
      return
    }

    if let label = labelsSketch.find(byText: labelText).first {
      guard label.association != home.id else {
        return
      }

      let featureState: FeatureState = FeatureState(instance: self)
      let net: HomeWorkFF2BinNeuralNet = HomeWorkFF2BinNeuralNet(realmMapper: realmMapper,
                                                                 realmSyncer: realmSyncer,
                                                                 featureState: featureState)

      let place: CurrentPlace = CurrentPlace(id: home.id, start: now)
      let input: FeatureProducerInput = FeatureProducerInput(date: now, place: place)
      featureState.update(input)
      net.update()

      if let oldState = net.state.value, case .home = oldState.0 {
        let decay = getDecay(updated: label.updated)
        if oldState.1.vector[0] * decay > state.1.vector[0] {
          return
        }
      }
    }
    let update = labelsSketch.add(text: labelText, id: home.id, unique: true)
    realmMapper.write(update)
  }

  func updateWorkLabel(fromState state: (HomeWorkFF2BinNeuralNet.Value, Feature)?) {
    guard let state = state,
          let labelText = state.0.text,
          case .work(let work) = state.0 else {
      return
    }

    if let label = labelsSketch.find(byText: labelText).first {
      guard label.association != work.id else {
        return
      }

      let featureState: FeatureState = FeatureState(instance: self)
      let net: HomeWorkFF2BinNeuralNet = HomeWorkFF2BinNeuralNet(realmMapper: realmMapper,
                                                                 realmSyncer: realmSyncer,
                                                                 featureState: featureState)

      let place: CurrentPlace = CurrentPlace(id: work.id, start: now)
      let input: FeatureProducerInput = FeatureProducerInput(date: now, place: place)
      featureState.update(input)
      net.update()

      if let oldState = net.state.value, case .work = oldState.0 {
        let decay = getDecay(updated: label.updated)
        if oldState.1.vector[1] * decay > state.1.vector[1] {
          return
        }
      }
    }
    let update = labelsSketch.add(text: labelText, id: work.id, unique: true)
    realmMapper.write(update)
  }

  func setCycleInitialAssociation(fromState state: (HomeWorkFF2BinNeuralNet.Value, Feature)?) {
    guard let state = state else {
      return
    }
    switch state.0 {
    case .home(let place):
      let update = homeCyclesSketch.setInitialAssociation(initialAssociation: place.id)
      realmMapper.write(update)
    case .work(let place):
      let update = workCyclesSketch.setInitialAssociation(initialAssociation: place.id)
      realmMapper.write(update)
    default:
      break
    }
  }

}

private func getDecay(updated: Date) -> Double {
  // A sigmoid function decay from 0->360 days, 15% decay by 360 days of inactivity
  // https://imgur.com/a/cF7lV
  let halfLife: Double = 360.0
  let daysOld: Double = now.timeIntervalSince(updated) / (3600 * 24.0)
  let xShift: Double = 12 * (daysOld / (2*halfLife))
  let sigmoidF: Double = daysOld > halfLife ? 0.5 : 1 - (1 / (1 + exp(-(xShift - 6))))
  return sigmoidF
}


