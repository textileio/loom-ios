import Foundation

public extension SetSDK {

  public func getDwellTimeDuration() -> DurationConstraint? {
    guard
      let hotBin = featureManager.getHotBinIndex(forFeature: "duration_ff_5bin")
      else { return nil }

    switch hotBin {
    case 0: return .max(value: .fifteenMinutes)
    case 1: return .minMax(minValue: .fifteenMinutes, maxValue: .oneHour)
    case 2: return .minMax(minValue: .oneHour, maxValue: .eightHours)
    case 3: return .minMax(minValue: .eightHours, maxValue: .sixteenHours)
    case 4: return .min(value: .sixteenHours)
    default: return nil
    }
  }

}