import Foundation

internal final class PassThroughInterpreter: FeatureInterpreter, InterpreterLogSyncer, Updatable {
  typealias T = Date
  typealias V = Date
  typealias I = (Date, FeatureCollection) // This will get nicer in Swift 4

  let state: Variable<(Date, Feature)?> = Variable(nil)

  let name = "passThrough"
  let header: [String] = []

  let featureState: FeatureState

  lazy private(set) var logs: Observable<SketchUpdate<InterpreterLog>> = self.latestLog.filterAndShare()
  let latestLog: Variable<SketchUpdate<InterpreterLog>?> = Variable(nil)

  init(featureState: FeatureState) {
    self.featureState = featureState
  }

  func update() {
    update(featureState.activity.feature(),
           featureState.application.feature(),
           featureState.arrivalNormality.feature(),
           featureState.battery.feature(),
           featureState.checkInOccurrences.feature(),
           featureState.checkOutOccurrences.feature(),
           featureState.currentTime.feature(),
           featureState.daytimeOccurrenceProportion.feature(),
           featureState.departureNormality.feature(),
           featureState.dwellDuration.feature(),
           featureState.dwellStart.feature(),
           featureState.elevenToThreeProportion.feature(),
           featureState.isWeekend.feature(),
           featureState.medianDwellTime.feature(),
           featureState.nineToFiveProportion.feature(),
           featureState.partOfDay.feature(),
           featureState.placeDurationNormality.feature(),
           featureState.placeRankInboundTransitionsPercentile.feature(),
           featureState.rankTotalDurationPercentile.feature(),
           featureState.placeRankOutboundTransitionsPercentile.feature(),
           featureState.placeNormality.feature(),
           featureState.weekdayOccurrenceProportion.feature(),
           featureState.wifi.feature(),
           requireAll: false,
           withValue: featureState.currentTime.value())
  }

  func interpret(input: Date, output: [Double]) -> (Date?, String?) {
    return (input, nil)
  }

  func getHeader(collection: FeatureCollection) -> [String] {
    return collection.getHeader()
  }
}
