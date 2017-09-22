import Foundation
import RxSwift

internal final class DurationFF5BinNeuralNet: NeuralNet, FeatureInterpreter, InterpreterLogSyncer, InterpreterLogValidator {
  static let name: String = "duration_ff_5bin"
  static let version: Int = 7

  typealias T = DurationPredictionBounds
  typealias V = DwellDurationFeature.Value

  let state: Variable<(DurationPredictionBounds, Feature)?> = Variable(nil)

  var name: String = DurationFF5BinNeuralNet.name
  let header: [String] = NeuralNet.header(length: 5)
  let version: Int = DurationFF5BinNeuralNet.version

  lazy private(set) var updates: Observable<SketchUpdate<InterpreterLog>> = self.latestUpdate.filterAndShare()
  let latestUpdate: Variable<SketchUpdate<InterpreterLog>?> = Variable(nil)

  lazy private(set) var logs: Observable<SketchUpdate<InterpreterLog>> = self.latestLog.filterAndShare()
  let latestLog: Variable<SketchUpdate<InterpreterLog>?> = Variable(nil)

  convenience init(layerData: [LayerData] = [], optimizerData: OptimizerData? = nil) {
    let configuration = DurationFF5BinNeuralNetConfig()
    self.init(configuration: configuration, version: DurationFF5BinNeuralNet.version, layerData: layerData, optimizerData: optimizerData)
  }

  func interpret(input: DwellDurationFeature.Value, output: [Double]) -> (DurationPredictionBounds?, String?) {
    guard let max = output.max(),
          let hot = output.index(of: max),
          let boundary: Durations.BinBoundary = input.boundaries[safe: hot]
      else {
      return (nil, nil)
    }

    let confidence: Double = input.prediction.confidence()
    let state: DurationPredictionBounds
    switch boundary {
    case .zero:
      state = .max(value: .fifteenMinutes, confidence: confidence)
    case .fifteenMinutes:
      state = .minMax(minValue: .fifteenMinutes, maxValue: .oneHour, confidence: confidence)
    case .oneHour:
      state = .minMax(minValue: .oneHour, maxValue: .eightHours, confidence: confidence)
    case .eightHours:
      state = .minMax(minValue: .eightHours, maxValue: .sixteenHours, confidence: confidence)
    case .sixteenHours:
      state = .min(value: .sixteenHours, confidence: confidence)
    }

    return (state, input.place.id)
  }
}
