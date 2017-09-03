import Foundation

public extension SetSDK {

  public static func getDwellTimePrediction() -> DurationPredictionBounds? {
    return SetSDK.instance.dwellTimePrediction.prediction.value
  }

}
