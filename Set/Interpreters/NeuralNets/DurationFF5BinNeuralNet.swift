import Foundation
import RealmSwift

internal final class DurationFF5BinNeuralNet: NeuralNet, FeatureInterpreter, InterpreterLogSyncer, InterpreterLogValidator {
  typealias T = DurationPredictionBounds
  typealias V = DwellDurationFeature.Value
  typealias R = DwellSummary

  let state: Variable<(DurationPredictionBounds, Feature)?> = Variable(nil)

  let realmMapper: RealmMapper
  let storage: Storage?

  init(realmMapper: RealmMapper, storage: Storage?, realmSyncer: RealmSyncer) {
    self.realmMapper = realmMapper
    self.storage = storage
    let configuration = DurationFF5BinNeuralNetConfig()
    let optimizer = RMSProp(loss: CategoricalCrossentropy())
    let optimizerData: OptimizerData? = storage?.retrieveObject(forKey: Storage.Keys.durationNeuralNetOptimizerData)
    let layerData: [LayerData] = storage?.retrieveObject(forKey: Storage.Keys.durationNeuralNetLayerData) ?? []
    super.init(realmSyncer: realmSyncer,
              configuration: configuration,
              name: "durationFF5Bin",
              length: 5,
              version: 7,
              optimizer: optimizer,
              optimizerData: optimizerData,
              layerData: layerData)
  }

  func interpret(input: DwellDurationFeature.Value, output: [Double]) -> (DurationPredictionBounds?, String?) {
    guard output.count == input.boundaries.count,
          let max = output.max(),
          let hot = output.index(of: max),
          let boundary: Durations.BinBoundary = input.boundaries[safe: hot] else {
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
      state = .minMax(minValue: .sixteenHours, maxValue: .oneDay, confidence: confidence)
    case .oneDay:
      state = .min(value: .oneDay, confidence: confidence)
    }

    return (state, input.place.id)
  }

  func validate(logs: [InterpreterLog], with actual: DwellSummary) -> [InterpreterLog] {
    var validated: [InterpreterLog] = []

    // Validate each log with the observed duration value
    for log in logs {
      guard let output = log.output,
            output.association == actual.placeId,
            let max = output.vector.max(),
            let selectedBin = output.vector.index(of: max),
            let validationData = log.validationData,
            let initialDuration = validationData[safe: 1] else {
        continue
      }

      // Determine the correct bin index from the observed duration value
      let correctBin = getBinIndex(forValue: actual.duration, initialDuration: initialDuration)

      // If the log output is correct, mark it as validated
      guard selectedBin != correctBin else {
        validated.append(log.validate())
        continue
      }

      // Create the correct output vector
      let vector = OneHotEncoder.encode(labels: [correctBin], count: header.count).map { Double($0) }

      // Mark the log as validated and add the correction
      validated.append(log.validate(correction: Feature(name: output.name,
                                                        created: actual.endTimestamp,
                                                        header: output.header,
                                                        vector: vector,
                                                        version: output.version,
                                                        association: output.association)))
    }

    let trainingData = getTrainingData(fromValidatedLogs: validated)

    if let (optimizerData, layerData) = train(inputs: trainingData.inputs, targets: trainingData.targets) {
      try? storage?.store(object: optimizerData, withKey: Storage.Keys.durationNeuralNetOptimizerData)
      try? storage?.store(object: layerData, withKey: Storage.Keys.durationNeuralNetLayerData)
    }

    return validated
  }

  func getValidationData(input: DwellDurationFeature.Value) -> [Double]? {
    return [input.place.start.timeIntervalSince1970, input.place.duration]
  }

  // Gets the index of the bin that the given value falls into
  func getBinIndex(forValue value: Double, initialDuration: Double) -> Int {
    var index: Int = 0
    let bins: [Double] = Durations.BinBoundary.all.map { $0.rawValue + initialDuration }
    for (i, val) in bins.enumerated() where value > val {
      index = i
    }
    return index
  }
}
