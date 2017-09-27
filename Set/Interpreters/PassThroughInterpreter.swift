import Foundation
import RxSwift

internal final class PassThroughInterpreter: FeatureInterpreter, InterpreterLogSyncer {
  typealias T = Date
  typealias V = Date

  let state: Variable<(Date, Feature)?> = Variable(nil)

  let name = "dummyInterpreter"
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

    input(featureState.activity.feature(),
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
          withValue: featureState.currentTime.value(),
          requireAllDrivers: false,
          disposedBy: disposedBy)
  }

  func interpret(input: Date, output: [Double]) -> (Date?, String?) {
    return (input, nil)
  }

}


