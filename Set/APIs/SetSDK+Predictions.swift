import Foundation

public extension SetSDK {

  public static func getContextEventPrediction() -> EventPrediction? {
    guard SetSDK.instance.running else {
      return nil
    }
    return SetSDK.instance.eventContextInterpreter.state.value?.0
  }
}
