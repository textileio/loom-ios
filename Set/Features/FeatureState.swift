import Foundation

internal struct FeatureProducerInput {
  let date: Date
  let applicationState: ApplicationState?
  let batteryState: BatteryState?
  let gpsLocationState: GPSLocationState.State?
  let wifiLocationState: WifiLocationState.WifiState?
  let activityType: ActivityType?
  let eventName: String?
  let place: CurrentPlace?
  let trip: CurrentTrip?
  let homeCycle: CurrentCycle?
  let workCycle: CurrentCycle?

  init(date: Date,
       applicationState: ApplicationState? = nil,
       batteryState: BatteryState? = nil,
       gpsLocationState: GPSLocationState.State? = nil,
       wifiLocationState: WifiLocationState.WifiState? = nil,
       activityType: ActivityType? = nil,
       eventName: String? = nil,
       place: CurrentPlace? = nil,
       trip: CurrentTrip? = nil,
       homeCycle: CurrentCycle? = nil,
       workCycle: CurrentCycle? = nil) {
    self.date = date
    self.applicationState = applicationState
    self.batteryState = batteryState
    self.gpsLocationState = gpsLocationState
    self.wifiLocationState = wifiLocationState
    self.activityType = activityType
    self.eventName = eventName
    self.place = place
    self.trip = trip
    self.homeCycle = homeCycle
    self.workCycle = workCycle
  }
}

internal final class FeatureState {
  let instance: SetSDK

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
  let homeCycle: HomeCycleFeature
  let isWeekend: IsWeekendFeature
  let medianDwellTime: MedianDwellDurationFeature
  let nineToFiveProportion: NineToFiveProportionFeature
  let partOfDay: PartOfDayFeature
  let placeDurationNormality: PlaceDurationNormalityFeature
  let placeNormality: PlaceNormalityFeature
  let placeRankInboundTransitionsPercentile: PlaceRankInboundTransitionsPercentileFeature
  let placeRankOutboundTransitionsPercentile: PlaceRankOutboundTransitionsPercentileFeature
  let rankTotalDurationPercentile: RankTotalDurationPercentileFeature
  let weekdayOccurrenceProportion: WeekdayOccurrenceProportionFeature
  let wifi: WifiFeature
  let workCycle: WorkCycleFeature
  let chargingConsistency: ChargingConsistencyFeature

  let homeWorkNeuralNet: HomeWorkFF2BinNeuralNet
  let eventContextInterpreter: EventContextInterpreter
  let passThroughInterpreter: PassThroughInterpreter

  init(instance: SetSDK) {
    self.instance = instance

    // Create features
    activity = ActivityFeature()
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
    homeCycle = HomeCycleFeature()
    isWeekend = IsWeekendFeature()
    medianDwellTime = MedianDwellDurationFeature(source: instance.dwellTimesSketch)
    nineToFiveProportion = NineToFiveProportionFeature(source: instance.occurrencesSketch)
    partOfDay = PartOfDayFeature()
    placeDurationNormality = PlaceDurationNormalityFeature(source: instance.durationsSketch)
    placeNormality = PlaceNormalityFeature(source: instance.occurrencesSketch)
    placeRankInboundTransitionsPercentile =
      PlaceRankInboundTransitionsPercentileFeature(source: instance.transitionsSketch)
    placeRankOutboundTransitionsPercentile =
      PlaceRankOutboundTransitionsPercentileFeature(source: instance.transitionsSketch)
    rankTotalDurationPercentile = RankTotalDurationPercentileFeature(source: instance.dwellTimesSketch)
    weekdayOccurrenceProportion = WeekdayOccurrenceProportionFeature(source: instance.weekDaySketch)
    wifi = WifiFeature()
    workCycle = WorkCycleFeature()
    chargingConsistency = ChargingConsistencyFeature(source: instance.chargingSketch)

    // Create feature interpreters
    homeWorkNeuralNet =
      HomeWorkFF2BinNeuralNet(realmMapper: instance.realmMapper, realmSyncer: instance.realmSyncer)
    eventContextInterpreter = EventContextInterpreter(realmMapper: instance.realmMapper)
    passThroughInterpreter = PassThroughInterpreter(realmSyncer: instance.realmSyncer)
  }

  func update(_ input: FeatureProducerInput) {

    // Update features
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
    homeCycle.update(input)
    isWeekend.update(input)
    medianDwellTime.update(input)
    nineToFiveProportion.update(input)
    partOfDay.update(input)
    placeDurationNormality.update(input)
    placeNormality.update(input)
    placeRankInboundTransitionsPercentile.update(input)
    placeRankOutboundTransitionsPercentile.update(input)
    rankTotalDurationPercentile.update(input)
    weekdayOccurrenceProportion.update(input)
    wifi.update(input)
    workCycle.update(input)
    chargingConsistency.update(input)

    // Update home-work neural net
    homeWorkNeuralNet.update(rankTotalDurationPercentile.feature(),
                             placeRankOutboundTransitionsPercentile.feature(),
                             placeRankInboundTransitionsPercentile.feature(),
                             weekdayOccurrenceProportion.feature(),
                             daytimeOccurrenceProportion.feature(),
                             medianDwellTime.feature(),
                             withValue: dwellStart.value())

    // Update pass through feature collection
    passThroughInterpreter.update(activity.feature(),
                                  application.feature(),
                                  arrivalNormality.feature(),
                                  battery.feature(),
                                  checkInOccurrences.feature(),
                                  checkOutOccurrences.feature(),
                                  currentTime.feature(),
                                  daytimeOccurrenceProportion.feature(),
                                  departureNormality.feature(),
                                  dwellDuration.feature(),
                                  dwellStart.feature(),
                                  elevenToThreeProportion.feature(),
                                  isWeekend.feature(),
                                  medianDwellTime.feature(),
                                  nineToFiveProportion.feature(),
                                  partOfDay.feature(),
                                  placeDurationNormality.feature(),
                                  placeRankInboundTransitionsPercentile.feature(),
                                  rankTotalDurationPercentile.feature(),
                                  placeRankOutboundTransitionsPercentile.feature(),
                                  placeNormality.feature(),
                                  weekdayOccurrenceProportion.feature(),
                                  wifi.feature(),
                                  homeWorkNeuralNet.feature(),
                                  chargingConsistency.feature(),
                                  requireAll: false,
                                  withValue: currentTime.value())

    // Update event context interpreter only on an event-type tick
    if let eventName = input.eventName {
      eventContextInterpreter.update(currentTime.feature(), partOfDay.feature(), withValue: eventName)
    }
  }
}
