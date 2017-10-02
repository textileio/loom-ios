import Foundation
import RxSwift

/// WiFi information
internal final class WifiFeature: FeatureProducer {
  typealias T = WifiLocationState.WifiState

  let state: Variable<(WifiLocationState.WifiState, Feature)?> = Variable(nil)
  var tickId: String?

  let name = "wifi"
  let header = WifiLocationState.WifiState.header

  func produce(input: FeatureProducerInput) -> (WifiLocationState.WifiState, Feature)? {
    print("wifi feature updated")
    guard let state = input.wifiLocationState else { return nil }
    let vector: [Double] = state.encode()

    return (
      state,
      toFeature(vector, date: now, tickId: input.tickId)
    )
  }

}
