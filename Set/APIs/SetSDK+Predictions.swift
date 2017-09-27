import Foundation

public extension SetSDK {

  public static func getDwellTimePrediction() -> DurationPredictionBounds? {
    guard SetSDK.instance.running else {
      return nil
    }
    return SetSDK.instance.durationNeuralNet.state.value?.0
  }

  public static func getContextEventPrediction() -> EventPrediction? {
    guard SetSDK.instance.running else {
      return nil
    }
    return SetSDK.instance.eventContextInterpreter.state.value?.0
  }

}
