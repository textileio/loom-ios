import Foundation
import RxSwift

/// Current dwell information
internal class DwellFeature: FeatureProducer {
  typealias E = Dwell

  let state: Variable<Dwell?> = Variable(nil)
  let output: Variable<Feature?> = Variable(nil)

  var name = "dwell"
  var header = ["duration"]

  func produce(atDate date: Date = now) -> (Dwell, Feature)? {
    let dwellOptional: Dwell?
    if SetSDK.instance.locationEnabled.value,
       case .place(let cluster, let begin, _) = SetSDK.instance.locationState.currentState.value {
      dwellOptional = Dwell(id: cluster.id,
                            start: begin,
                            duration: SetSDK.instance.locationState.currentState.value.duration)
    } else if !SetSDK.instance.locationEnabled.value,
              case .place(let wifi, let begin, _) = SetSDK.instance.wifiLocationState.currentState.value {
      dwellOptional = Dwell(id: wifi.id,
                            start: begin,
                            duration: SetSDK.instance.wifiLocationState.currentState.value.duration)
    }
    guard let dwell = dwellOptional else { return nil }
    let vector: [Double] = [
      dwell.duration
    ]

    return (
      dwell,
      Feature(name: name, created: now, header: header, vector: vector, version: version, association: dwell.id)
    )
  }

}
