import Foundation

public extension SetSDK {

  public func getDwellTimeDuration() -> DurationConstraint? {
    guard
      let hotBin = SetSDK.instance.featureState.getHotBinIndex(forFeature: "duration_ff_4bin")
      else { return nil }

    switch hotBin {
    case 0: return .max(value: .fifteenMinutes)
    case 1: return .max(value: .oneHour)
    case 2: return .max(value: .eightHours)
    case 3: return .max(value: .sixteenHours)
    case 4: return .min(value: .sixteenHours)
    default: return nil
    }
  }

}