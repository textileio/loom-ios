import Foundation
import RxSwift

/// WiFi information
internal final class WifiFeature: FeatureProducer {
  typealias T = WifiLocationState.WifiState
  typealias I = WifiLocationState.WifiState

  let state: Variable<(WifiLocationState.WifiState, Feature)?> = Variable(nil)

  let name = "wifi"
  let header = WifiLocationState.WifiState.header

  func produce(input: WifiLocationState.WifiState) -> (WifiLocationState.WifiState, Feature)? {
    let vector: [Double] = input.encode()

    return (
      input,
      toFeature(vector, date: now)
    )
  }

}
