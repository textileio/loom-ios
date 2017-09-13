import UIKit
import RxSwift

internal final class FeatureState {
  let dwell: DwellFeature
  let activity: ActivityFeature
  let application: ApplicationFeature
  let arrivalNormality: ArrivalNormalityFeature
  let battery: BatteryFeature
  let checkInOccurrences: CheckInOccurrencesFeature
  let checkOutOccurrences: CheckOutOccurrencesFeature
//  let currentTime: FeatureWrapper<Date>?
//  let daytimeOccurrenceProportion: FeatureWrapper<[Double]>?
//  let departureTiming: FeatureWrapper<Condition>?
//  let dwellDuration: FeatureWrapper<TimeInterval>?
//  let dwellEnd: FeatureWrapper<Date>?
//  let dwellStart: FeatureWrapper<Date>?
//  let elevenToThreeProportion: FeatureWrapper<Double>?
//  let isWeekend: FeatureWrapper<Bool>?
//  let medianDwellTime: FeatureWrapper<TimeInterval>?
//  let nineToFiveProportion: FeatureWrapper<Double>?
//  let partOfDay: FeatureWrapper<PartOfDay>?
//  let placeRankInboundTransitionsPercentile: FeatureWrapper<Double>?
//  let rankTotalDurationPercentile: FeatureWrapper<Double>?
//  let placeRankOutboundTransitionsPercentile: FeatureWrapper<Double>?
//  let placeTimeNormality: FeatureWrapper<Condition>?
//  let weekdayOccurrenceProportion: FeatureWrapper<[Double]>?

  init() {
    dwell = DwellFeature()
    activity = ActivityFeature()
    application = ApplicationFeature()
    arrivalNormality = ArrivalNormalityFeature().source(dwell.state)
    battery = BatteryFeature()
    checkInOccurrences = CheckInOccurrencesFeature().source(dwell.state)
    checkOutOccurrences = CheckOutOccurrencesFeature().source(dwell.state)
  }

  func update(atDate date: Date) {
    dwell.update(atDate: date)
    activity.update(atDate: date)
    application.update(atDate: date)
    arrivalNormality.update(atDate: date)
    battery.update(atDate: date)
    checkInOccurrences.update(atDate: date)
    checkOutOccurrences.update(atDate: date)
  }

}
