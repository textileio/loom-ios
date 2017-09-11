import Foundation

public extension SetSDK {

  public static func getDwellTimePrediction() -> DurationPredictionBounds? {
    return SetSDK.instance.dwellTimePrediction.prediction.value
  }

  public static func getContextEventPrediction() -> EventContextDescription? {
    // Properties of EventContextPrediction include eventNames and context, also includes a string description.
    return SetSDK.instance.eventContextPrediction.prediction.value
  }

}
