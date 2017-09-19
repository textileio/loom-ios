import Foundation
import RxSwift
import CoreLocation

internal final class FeatureManager: Updatable {

  private let instance: SetSDK
  let state: FeatureState

  init(instance: SetSDK = SetSDK.instance) {
    self.instance = instance
    self.state = FeatureState(instance: instance)
  }

  func update() {
    state.update(input: getInput())
  }

  func getInput() -> FeatureProducerInput {
    var place: CurrentPlace?

    if instance.locationEnabled.value,
       case .place(let cluster, let begin, _) = instance.locationState.currentState.value {
      let label = instance.labelsSketch.find(byAssociation: cluster.id).first.flatMap { $0.text }
      place = CurrentPlace(id: cluster.id,
                           start: begin,
                           duration: instance.locationState.currentState.value.duration,
                           location: CLLocationCoordinate2D(latitude: cluster.median[1],
                                                            longitude: cluster.median[0]),
                           label: label)
    } else if !instance.locationEnabled.value,
              case .place(let wifi, let begin, _) = instance.wifiLocationState.currentState.value {
      var location: CLLocationCoordinate2D?
      if let clusterId = wifi.clusterId,
         let cluster = instance.placesSketch.find(byId: clusterId) {
        location = CLLocationCoordinate2D(latitude: cluster.median[1], longitude: cluster.median[0])
      }
      let label = instance.labelsSketch.find(byAssociation: wifi.id).first.flatMap { $0.text }
      place = CurrentPlace(id: wifi.id,
                           start: begin,
                           duration: instance.wifiLocationState.currentState.value.duration,
                           location: location,
                           label: label)
    }

    return FeatureProducerInput(date: now, place: place)
  }

}
