import Foundation

public extension SetSDK {

  public func getDwellTimeDuration() -> DurationConstraint? {
    guard
      let feature = SetSDK.instance.featureState.state["duration_ff_4bin"],
      let max = feature.vector.max(),
      let bin = feature.vector.index(of: max)
      else { return nil }

    switch bin {
    case 0: return .max(value: .fifteenMinutes)
    case 1: return .max(value: .oneHour)
    case 2: return .max(value: .eightHours)
    case 3: return .max(value: .sixteenHours)
    case 4: return .min(value: .sixteenHours)
    default: return nil
    }
  }

}