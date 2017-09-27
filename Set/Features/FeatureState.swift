import UIKit
import RxSwift

internal struct FeatureProducerInput {
  let date: Date
  let tickId: String
  let place: CurrentPlace?
  let trip: CurrentTrip?
  let gpsLocationState: LocationState.State?
  let wifiLocationState: WifiLocationState.WifiState?

  init(date: Date, tickId: String, place: CurrentPlace? = nil, trip: CurrentTrip? = nil, gpsLocationState: LocationState.State? = nil, wifiLocationState: WifiLocationState.WifiState? = nil) {
    self.date = date
    self.tickId = tickId
    self.place = place
    self.trip = trip
    self.gpsLocationState = gpsLocationState
    self.wifiLocationState = wifiLocationState
  }
}

internal final class FeatureState {

  private let input: Variable<FeatureProducerInput?> = Variable(nil)
  private let disposeBag: DisposeBag = DisposeBag()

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
    activity = ActivityFeature()
      .input(input, disposedBy: disposeBag)
    application = ApplicationFeature()
      .input(input, disposedBy: disposeBag)
    arrivalNormality = ArrivalNormalityFeature(source: instance.checkInSketch)
      .input(input, disposedBy: disposeBag)
    battery = BatteryFeature()
      .input(input, disposedBy: disposeBag)
    checkInOccurrences = CheckInOccurrencesFeature(source: instance.checkInSketch)
      .input(input, disposedBy: disposeBag)
    checkOutOccurrences = CheckOutOccurrencesFeature(source: instance.checkOutSketch)
      .input(input, disposedBy: disposeBag)
    currentTime = CurrentTimeFeature().input(input, disposedBy: disposeBag)
    daytimeOccurrenceProportion = DaytimeOccurrenceProportionFeature(source: instance.occurrencesSketch)
      .input(input, disposedBy: disposeBag)
    departureNormality = DepartureNormalityFeature(source: instance.checkOutSketch)
      .input(input, disposedBy: disposeBag)
    dwellDuration = DwellDurationFeature(source: instance.dwellTimesSketch)
      .input(input, disposedBy: disposeBag)
    dwellStart = DwellStartFeature()
      .input(input, disposedBy: disposeBag)
    elevenToThreeProportion = ElevenToThreeProportionFeature(source: instance.occurrencesSketch)
      .input(input, disposedBy: disposeBag)
    isWeekend = IsWeekendFeature()
      .input(input, disposedBy: disposeBag)
    medianDwellTime = MedianDwellDurationFeature(source: instance.dwellTimesSketch)
      .input(input, disposedBy: disposeBag)
    nineToFiveProportion = NineToFiveProportionFeature(source: instance.occurrencesSketch)
      .input(input, disposedBy: disposeBag)
    partOfDay = PartOfDayFeature()
      .input(input, disposedBy: disposeBag)
    placeDurationNormality = PlaceDurationNormalityFeature(source: instance.durationsSketch)
      .input(input, disposedBy: disposeBag)
    placeRankInboundTransitionsPercentile = PlaceRankInboundTransitionsPercentileFeature(source: instance.transitionsSketch)
      .input(input, disposedBy: disposeBag)
    rankTotalDurationPercentile = RankTotalDurationPercentileFeature(source: instance.dwellTimesSketch)
      .input(input, disposedBy: disposeBag)
    placeRankOutboundTransitionsPercentile = PlaceRankOutboundTransitionsPercentileFeature(source: instance.transitionsSketch)
      .input(input, disposedBy: disposeBag)
    placeNormality = PlaceNormalityFeature(source: instance.occurrencesSketch)
      .input(input, disposedBy: disposeBag)
    weekdayOccurrenceProportion = WeekdayOccurrenceProportionFeature(source: instance.weekDaySketch)
      .input(input, disposedBy: disposeBag)
    wifi = WifiFeature()
      .input(input, disposedBy: disposeBag)
  }

  func update(input: FeatureProducerInput) {
    self.input.value = input
  }

  public var all: [FeatureProducer] {
    return [activity, application, arrivalNormality, battery, checkInOccurrences, checkOutOccurrences, currentTime,
            daytimeOccurrenceProportion, departureNormality, dwellDuration, dwellStart, elevenToThreeProportion,
            isWeekend, medianDwellTime, nineToFiveProportion, partOfDay, placeDurationNormality,
            placeRankInboundTransitionsPercentile, placeRankOutboundTransitionsPercentile, placeNormality,
            weekdayOccurrenceProportion, wifi]
  }

}
