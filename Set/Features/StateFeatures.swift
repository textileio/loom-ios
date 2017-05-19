import Foundation

protocol StateFeaturesProtocol: class {
  var features: [Feature<AnyObject>] { get }

  func getFeature(byName: String) -> Feature<Any>?
}

class StateFeatures: StateFeaturesProtocol {

  var features: [Feature<AnyObject>] = []

  init() {
//    features = [
      _ = Feature<String>(self, base: TransitionStateId())
      //    TransitionState(state: self),
      //    TransitionStateId(state: self),
      //    TransitionStateDuration(state: self),
      //    TransitionStateEnd(state: self),
      //    TransitionStateKnown(state: self)
//    ]
  }

  func update() {
    features.forEach { $0.update() }
  }

  func getFeature(byName: String) -> Feature<Any>? {
    return nil
  }

//  func getFeature<C>(byName name: String) -> C where C: Feature {
//    return states.first(where: { $0.name == name })
//  }

}
