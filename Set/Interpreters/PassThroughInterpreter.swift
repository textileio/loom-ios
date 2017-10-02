import Foundation
import RxSwift

internal final class PassThroughInterpreter: FeatureInterpreter, InterpreterLogSyncer {
  typealias T = Date
  typealias V = Date

  let state: Variable<(Date, Feature)?> = Variable(nil)
  var tickId: String?

  let name = "passThrough"
  var header: [String] = []

  lazy private(set) var logs: Observable<SketchUpdate<InterpreterLog>> = self.latestLog.filterAndShare()
  let latestLog: Variable<SketchUpdate<InterpreterLog>?> = Variable(nil)

  func initialize(with featureState: FeatureState, disposedBy: DisposeBag) {
    header.append(contentsOf: featureState.activity.header)
    header.append(contentsOf: featureState.activity.header)
    header.append(contentsOf: featureState.application.header)
    header.append(contentsOf: featureState.arrivalNormality.header)
    header.append(contentsOf: featureState.battery.header)
    header.append(contentsOf: featureState.checkInOccurrences.header)
    header.append(contentsOf: featureState.checkOutOccurrences.header)
    header.append(contentsOf: featureState.currentTime.header)
    header.append(contentsOf: featureState.daytimeOccurrenceProportion.header)
    header.append(contentsOf: featureState.departureNormality.header)
    header.append(contentsOf: featureState.dwellDuration.header)
    header.append(contentsOf: featureState.dwellStart.header)
    header.append(contentsOf: featureState.elevenToThreeProportion.header)
    header.append(contentsOf: featureState.isWeekend.header)
    header.append(contentsOf: featureState.medianDwellTime.header)
    header.append(contentsOf: featureState.nineToFiveProportion.header)
    header.append(contentsOf: featureState.partOfDay.header)
    header.append(contentsOf: featureState.placeDurationNormality.header)
    header.append(contentsOf: featureState.placeRankInboundTransitionsPercentile.header)
    header.append(contentsOf: featureState.rankTotalDurationPercentile.header)
    header.append(contentsOf: featureState.placeRankOutboundTransitionsPercentile.header)
    header.append(contentsOf: featureState.placeNormality.header)
    header.append(contentsOf: featureState.weekdayOccurrenceProportion.header)
    header.append(contentsOf: featureState.wifi.header)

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

}


