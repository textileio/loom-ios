import Foundation

internal final class PassThroughInterpreter: FeatureInterpreter, InterpreterLogSyncer {
  typealias T = Date
  typealias V = Date
  typealias I = (Date, FeatureCollection) // This will get nicer in Swift 4

  let state: Variable<(Date, Feature)?> = Variable(nil)
  var tickId: String?

  let name = "passThrough"
  let header: [String] = []

  lazy private(set) var logs: Observable<SketchUpdate<InterpreterLog>> = self.latestLog.filterAndShare()
  let latestLog: Variable<SketchUpdate<InterpreterLog>?> = Variable(nil)

  func initialize(with featureState: FeatureState, disposedBy: DisposeBag) {
    input(featureState.activity.feature(require: false),
          featureState.application.feature(require: false),
          featureState.arrivalNormality.feature(require: false),
          featureState.battery.feature(require: false),
          featureState.checkInOccurrences.feature(require: false),
          featureState.checkOutOccurrences.feature(require: false),
          featureState.currentTime.feature(require: false),
          featureState.daytimeOccurrenceProportion.feature(require: false),
          featureState.departureNormality.feature(require: false),
          featureState.dwellDuration.feature(require: false),
          featureState.dwellStart.feature(require: false),
          featureState.elevenToThreeProportion.feature(require: false),
          featureState.isWeekend.feature(require: false),
          featureState.medianDwellTime.feature(require: false),
          featureState.nineToFiveProportion.feature(require: false),
          featureState.partOfDay.feature(require: false),
          featureState.placeDurationNormality.feature(require: false),
          featureState.placeRankInboundTransitionsPercentile.feature(require: false),
          featureState.rankTotalDurationPercentile.feature(require: false),
          featureState.placeRankOutboundTransitionsPercentile.feature(require: false),
          featureState.placeNormality.feature(require: false),
          featureState.weekdayOccurrenceProportion.feature(require: false),
          featureState.wifi.feature(require: false),
          withValue: featureState.currentTime.value(),
          disposedBy: disposedBy)
  }

  func interpret(input: Date, output: [Double]) -> (Date?, String?) {
    return (input, nil)
  }

  func getHeader(collection: FeatureCollection) -> [String] {
    return collection.getHeader()
  }
}
