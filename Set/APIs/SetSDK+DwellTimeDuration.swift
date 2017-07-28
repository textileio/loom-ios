import Foundation

public extension SetSDK {

  public static func getDwellTimeDuration() -> DurationPredictionBounds? {
    let set = SetSDK.instance
    guard
      let hotBin = set.featureManager.getHotBinIndex(forFeature: "duration_ff_5bin")
      else { return nil }

    switch hotBin {
    case 0: return .max(value: .fifteenMinutes, confidence: 0.5)
    case 1: return .minMax(minValue: .fifteenMinutes, maxValue: .oneHour, confidence: 0.5)
    case 2: return .minMax(minValue: .oneHour, maxValue: .eightHours, confidence: 0.5)
    case 3: return .minMax(minValue: .eightHours, maxValue: .sixteenHours, confidence: 0.5)
    case 4: return .min(value: .sixteenHours, confidence: 0.5)
    default: return nil
    }
  }

}