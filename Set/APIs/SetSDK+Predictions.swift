import Foundation

public extension SetSDK {

  public static func getContextEventPrediction() -> EventPrediction? {
    guard SetSDK.instance.state == .running else {
      return nil
    }
    return SetSDK.instance.featureManager.state.eventContextInterpreter.state.value?.0
  }
}
