import Foundation
import RealmSwift

internal final class DurationFF5BinNeuralNet: NeuralNet, FeatureInterpreter, InterpreterLogSyncer, InterpreterLogValidator, Updatable {
  typealias T = DurationPredictionBounds
  typealias V = DwellDurationFeature.Value
  typealias I = (DwellDurationFeature.Value, FeatureCollection) // This will get nicer in Swift 4
  typealias R = DwellSummary

  let state: Variable<(DurationPredictionBounds, Feature)?> = Variable(nil)

  lazy private(set) var updates: Observable<SketchUpdate<InterpreterLog>> = self.latestUpdate.filterAndShare()
  let latestUpdate: Variable<SketchUpdate<InterpreterLog>?> = Variable(nil)

  lazy private(set) var logs: Observable<SketchUpdate<InterpreterLog>> = self.latestLog.filterAndShare()
  let latestLog: Variable<SketchUpdate<InterpreterLog>?> = Variable(nil)

  convenience init(realm: Realm?, featureState: FeatureState) {
    let configuration = DurationFF5BinNeuralNetConfig()
    let optimizer = RMSProp(loss: CategoricalCrossentropy())
    self.init(realm: realm, featureState: featureState, configuration: configuration, name: "durationFF5Bin", length: 5, version: 7, optimizer: optimizer)
  }

  func update() {
    update(featureState.currentTime.feature(),
           featureState.dwellStart.feature(),
           featureState.dwellDuration.feature(),
           featureState.checkInOccurrences.feature(),
           featureState.checkOutOccurrences.feature(),
           featureState.battery.feature(),
           featureState.nineToFiveProportion.feature(),
           featureState.medianDwellTime.feature(),
           withValue: featureState.dwellDuration.value())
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
    train(inputs: trainingData.inputs, targets: trainingData.targets)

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
