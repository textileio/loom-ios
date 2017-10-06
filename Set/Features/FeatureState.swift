import UIKit

internal struct FeatureProducerInput {
  let date: Date
  let applicationState: UIApplicationState
  let batteryState: UIDeviceBatteryState
  let batteryLevel: Float
  let place: CurrentPlace?
  let trip: CurrentTrip?
  let gpsLocationState: LocationState.State?
  let wifiLocationState: WifiLocationState.WifiState?

  init(date: Date,
       applicationState: UIApplicationState = UIApplication.shared.applicationState,
       batteryState: UIDeviceBatteryState = UIDevice.current.batteryState,
       batteryLevel: Float = UIDevice.current.batteryLevel,
       place: CurrentPlace? = nil,
       trip: CurrentTrip? = nil,
       gpsLocationState: LocationState.State? = nil,
       wifiLocationState: WifiLocationState.WifiState? = nil) {
    self.date = date
    self.applicationState = applicationState
    self.batteryState = batteryState
    self.batteryLevel = batteryLevel
    self.place = place
    self.trip = trip
    self.gpsLocationState = gpsLocationState
    self.wifiLocationState = wifiLocationState
  }
}

internal final class FeatureState {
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
  let isWeekend: IsWeekendFeature
  let medianDwellTime: MedianDwellDurationFeature
  let nineToFiveProportion: NineToFiveProportionFeature
  let partOfDay: PartOfDayFeature
  let placeDurationNormality: PlaceDurationNormalityFeature
  let placeRankInboundTransitionsPercentile: PlaceRankInboundTransitionsPercentileFeature
  let rankTotalDurationPercentile: RankTotalDurationPercentileFeature
  let placeRankOutboundTransitionsPercentile: PlaceRankOutboundTransitionsPercentileFeature
  let placeNormality: PlaceNormalityFeature
  let weekdayOccurrenceProportion: WeekdayOccurrenceProportionFeature
  let wifi: WifiFeature

  init(instance: SetSDK) {
    activity = ActivityFeature(source: instance.configuration.activityRecordProvider)
    application = ApplicationFeature()
    arrivalNormality = ArrivalNormalityFeature(source: instance.checkInSketch)
    battery = BatteryFeature()
    checkInOccurrences = CheckInOccurrencesFeature(source: instance.checkInSketch)
    checkOutOccurrences = CheckOutOccurrencesFeature(source: instance.checkOutSketch)
    currentTime = CurrentTimeFeature()
    daytimeOccurrenceProportion = DaytimeOccurrenceProportionFeature(source: instance.occurrencesSketch)
    departureNormality = DepartureNormalityFeature(source: instance.checkOutSketch)
    dwellDuration = DwellDurationFeature(source: instance.dwellTimesSketch)
    dwellStart = DwellStartFeature()
    elevenToThreeProportion = ElevenToThreeProportionFeature(source: instance.occurrencesSketch)
    isWeekend = IsWeekendFeature()
    medianDwellTime = MedianDwellDurationFeature(source: instance.dwellTimesSketch)
    nineToFiveProportion = NineToFiveProportionFeature(source: instance.occurrencesSketch)
    partOfDay = PartOfDayFeature()
    placeDurationNormality = PlaceDurationNormalityFeature(source: instance.durationsSketch)
    placeRankInboundTransitionsPercentile = PlaceRankInboundTransitionsPercentileFeature(source: instance.transitionsSketch)
    rankTotalDurationPercentile = RankTotalDurationPercentileFeature(source: instance.dwellTimesSketch)
    placeRankOutboundTransitionsPercentile = PlaceRankOutboundTransitionsPercentileFeature(source: instance.transitionsSketch)
    placeNormality = PlaceNormalityFeature(source: instance.occurrencesSketch)
    weekdayOccurrenceProportion = WeekdayOccurrenceProportionFeature(source: instance.weekDaySketch)
    wifi = WifiFeature()
  }

  func update(_ input: FeatureProducerInput) {
    activity.update(input)
    application.update(input)
    arrivalNormality.update(input)
    battery.update(input)
    checkInOccurrences.update(input)
    checkOutOccurrences.update(input)
    currentTime.update(input)
    daytimeOccurrenceProportion.update(input)
    departureNormality.update(input)
    dwellDuration.update(input)
    dwellStart.update(input)
    elevenToThreeProportion.update(input)
    isWeekend.update(input)
    medianDwellTime.update(input)
    nineToFiveProportion.update(input)
    partOfDay.update(input)
    placeDurationNormality.update(input)
    placeRankInboundTransitionsPercentile.update(input)
    rankTotalDurationPercentile.update(input)
    placeRankOutboundTransitionsPercentile.update(input)
    placeNormality.update(input)
    weekdayOccurrenceProportion.update(input)
    wifi.update(input)
  }
}
