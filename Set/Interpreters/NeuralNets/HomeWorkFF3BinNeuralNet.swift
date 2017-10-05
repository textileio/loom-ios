import Foundation

internal final class HomeWorkFF2BinNeuralNet: NeuralNet, FeatureInterpreter, InterpreterLogSyncer, Updatable {

//  struct Value {
//    let place: CurrentPlace
//    let isHome: Bool
//    let isWork: Bool
//  }
  enum Value {
    case home(place: CurrentPlace)
    case work(place: CurrentPlace)
    case unknown
  }


  typealias T = Value
  typealias V = CurrentPlace
  typealias I = (CurrentPlace, FeatureCollection) // This will get nicer in Swift 4

  let state: Variable<(Value, Feature)?> = Variable(nil)

  lazy private(set) var logs: Observable<SketchUpdate<InterpreterLog>> = self.latestLog.filterAndShare()
  let latestLog: Variable<SketchUpdate<InterpreterLog>?> = Variable(nil)

  convenience init(featureState: FeatureState) {
    let configuration = HomeWorkFF2BinNeuralNetConfig()
    self.init(featureState: featureState, configuration: configuration, name: "homeWorkFF2Bin", length: 2, version: 7)
  }

  func update() {
    update(featureState.rankTotalDurationPercentile.feature(),
           featureState.placeRankOutboundTransitionsPercentile.feature(),
           featureState.placeRankInboundTransitionsPercentile.feature(),
           featureState.weekdayOccurrenceProportion.feature(),
           featureState.daytimeOccurrenceProportion.feature(),
           featureState.medianDwellTime.feature(),
           withValue: featureState.dwellStart.value())
  }

  func interpret(input: CurrentPlace, output: [Double]) -> (Value?, String?) {
    print(input)
    guard let home = output[safe: 0],
          let work = output[safe: 1] else {
      return (nil, nil)
    }
    if home > 0.95 {
      return (
        Value.home(place: input),
        input.id
      )
    } else if work > 0.95 {
      return (
        Value.work(place: input),
        input.id
      )
    } else {
      return (
        Value.unknown,
        input.id
      )
    }
//    var value: Value
//    return (
//      Value(place: input, isHome: true, isWork: work > 0.95),
////      Value(place: input, isHome: home > 0.95, isWork: work > 0.95),
//      input.id
//    )
  }
}
