import Foundation
import RxSwift

internal final class DwellTimePrediction: Prediction {
  typealias T = DurationPredictionBounds
  let prediction: Variable<DurationPredictionBounds?> = Variable(nil)

  func update() {
//    guard let hotBin = SetSDK.instance.featureManager.getHotBinIndex(forFeature: "duration_ff_5bin")
//      else {
//      prediction.value = nil
//      return
//    }
//    switch hotBin {
//    case 0: prediction.value = .max(value: .fifteenMinutes, confidence: 0.5)
//    case 1: prediction.value = .minMax(minValue: .fifteenMinutes, maxValue: .oneHour, confidence: 0.5)
//    case 2: prediction.value = .minMax(minValue: .oneHour, maxValue: .eightHours, confidence: 0.5)
//    case 3: prediction.value = .minMax(minValue: .eightHours, maxValue: .sixteenHours, confidence: 0.5)
//    case 4: prediction.value = .min(value: .sixteenHours, confidence: 0.5)
//    default: prediction.value = nil
//    }
  }

}
