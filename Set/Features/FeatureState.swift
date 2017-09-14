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
  let currentTime: CurrentTimeFeature
  let daytimeOccurrenceProportion: DaytimeOccurrenceProportionFeature
  let departureNormality: DepartureNormalityFeature
  let dwellDuration: DwellDurationFeature
  let dwellStart: DwellStartFeature
  let elevenToThreeProportion: ElevenToThreeProportionFeature
  let isDwellingLonger: IsDwellingLongerFeature
  let isWeekend: IsWeekendFeature
  let medianDwellTime: MedianDwellDurationFeature
  let nineToFiveProportion: NineToFiveProportionFeature
  let partOfDay: PartOfDayFeature
  let placeRankInboundTransitionsPercentile: PlaceRankInboundTransitionsPercentileFeature
  let rankTotalDurationPercentile: RankTotalDurationPercentileFeature
  let placeRankOutboundTransitionsPercentile: PlaceRankOutboundTransitionsPercentileFeature
  let placeNormality: PlaceNormalityFeature
  let weekdayOccurrenceProportion: WeekdayOccurrenceProportionFeature

  init() {
    dwell = DwellFeature()
    activity = ActivityFeature()
    application = ApplicationFeature()
    arrivalNormality = ArrivalNormalityFeature().source(dwell.state)
    battery = BatteryFeature()
    checkInOccurrences = CheckInOccurrencesFeature().source(dwell.state)
    checkOutOccurrences = CheckOutOccurrencesFeature().source(dwell.state)
    currentTime = CurrentTimeFeature()
    daytimeOccurrenceProportion = DaytimeOccurrenceProportionFeature().source(dwell.state)
    departureNormality = DepartureNormalityFeature().source(dwell.state)
    dwellDuration = DwellDurationFeature().source(dwell.state)
    dwellStart = DwellStartFeature().source(dwell.state)
    elevenToThreeProportion = ElevenToThreeProportionFeature().source(dwell.state)
    isDwellingLonger = IsDwellingLongerFeature().source(dwell.state)
    isWeekend = IsWeekendFeature()
    medianDwellTime = MedianDwellDurationFeature().source(dwell.state)
    nineToFiveProportion = NineToFiveProportionFeature().source(dwell.state)
    partOfDay = PartOfDayFeature()
    placeRankInboundTransitionsPercentile = PlaceRankInboundTransitionsPercentileFeature().source(dwell.state)
    rankTotalDurationPercentile = RankTotalDurationPercentileFeature().source(dwell.state)
    placeRankOutboundTransitionsPercentile = PlaceRankOutboundTransitionsPercentileFeature().source(dwell.state)
    placeNormality = PlaceNormalityFeature().source(dwell.state)
    weekdayOccurrenceProportion = WeekdayOccurrenceProportionFeature().source(dwell.state)
  }

  func update(atDate date: Date) {
    dwell.update(atDate: date)
    activity.update(atDate: date)
    application.update(atDate: date)
    arrivalNormality.update(atDate: date)
    battery.update(atDate: date)
    checkInOccurrences.update(atDate: date)
    checkOutOccurrences.update(atDate: date)
    currentTime.update(atDate: date)
    departureNormality.update(atDate: date)
    dwellDuration.update(atDate: date)
    dwellStart.update(atDate: date)
    elevenToThreeProportion.update(atDate: date)
    isDwellingLonger.update(atDate: date)
    isWeekend.update(atDate: date)
    medianDwellTime.update(atDate: date)
    nineToFiveProportion.update(atDate: date)
    partOfDay.update(atDate: date)
    placeRankInboundTransitionsPercentile.update(atDate: date)
    rankTotalDurationPercentile.update(atDate: date)
    placeRankOutboundTransitionsPercentile.update(atDate: date)
    placeNormality.update(atDate: date)
    weekdayOccurrenceProportion.update(atDate: date)
  }

}
