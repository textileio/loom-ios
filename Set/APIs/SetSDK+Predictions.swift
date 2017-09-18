import Foundation

public extension SetSDK {

  public static func getDwellTimePrediction() -> DurationPredictionBounds? {
    guard SetSDK.instance.running else { return nil }
    return SetSDK.instance.dwellTimePrediction.prediction.value
  }

  public static func getContextEventPrediction() -> EventPrediction? {
    guard SetSDK.instance.running else { return nil }
    // Properties of EventContextPrediction include eventNames and context, also includes a string description.
    return SetSDK.instance.eventContextPrediction.prediction.value
  }

}
