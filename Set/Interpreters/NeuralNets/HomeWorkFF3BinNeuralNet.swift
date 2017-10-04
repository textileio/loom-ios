import Foundation

internal final class HomeWorkFF2BinNeuralNet: NeuralNet, FeatureInterpreter, InterpreterLogSyncer {

  struct Value {
    let place: CurrentPlace
    let isHome: Bool
    let isWork: Bool
  }

  typealias T = Value
  typealias V = CurrentPlace
  typealias I = (CurrentPlace, FeatureCollection) // This will get nicer in Swift 4

  let state: Variable<(Value, Feature)?> = Variable(nil)
  var tickId: String?

  lazy private(set) var logs: Observable<SketchUpdate<InterpreterLog>> = self.latestLog.filterAndShare()
  let latestLog: Variable<SketchUpdate<InterpreterLog>?> = Variable(nil)

  convenience init() {
    let configuration = HomeWorkFF2BinNeuralNetConfig()
    self.init(configuration: configuration, name: "homeWorkFF3Bin", length: 2, version: 7)
  }

  func initialize(with featureState: FeatureState, disposedBy: DisposeBag) {
    input(featureState.rankTotalDurationPercentile.feature(),
          featureState.placeRankOutboundTransitionsPercentile.feature(),
          featureState.placeRankInboundTransitionsPercentile.feature(),
          featureState.weekdayOccurrenceProportion.feature(),
          featureState.daytimeOccurrenceProportion.feature(),
          featureState.medianDwellTime.feature(),
          withValue: featureState.dwellStart.value(),
          disposedBy: disposedBy)
  }

  func interpret(input: CurrentPlace, output: [Double]) -> (Value?, String?) {
    print(input)
    guard let home = output[safe: 0],
          let work = output[safe: 1] else {
      return (nil, nil)
    }

    return (
      Value(place: input, isHome: true, isWork: work > 0.95),
//      Value(place: input, isHome: home > 0.95, isWork: work > 0.95),
      input.id
    )
  }
}
