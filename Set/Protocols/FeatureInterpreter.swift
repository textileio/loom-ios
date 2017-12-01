import Foundation

internal protocol InterpreterLogSyncer {
  var syncer: Syncer? { get }
}

internal protocol InterpreterLogValidator {
  associatedtype R
  var interpreterLogStorageKey: Storage.Keys { get }
  var storage: Storage? { get }
  func validate(logs: [InterpreterLog], with actual: R) -> [InterpreterLog]
}

internal protocol FeatureInterpreter: FeatureProducer where I == (V, FeatureCollection) {
  associatedtype V
  func interpret(input: V, output: [Double]) -> (T?, String?)
  func getHeader(collection: FeatureCollection) -> [String]
  func getVector(collection: FeatureCollection) -> [Double]?
  func getValidationData(input: V) -> [Double]?
  func sync(update: SketchUpdate<InterpreterLog>)
  func save(update: SketchUpdate<InterpreterLog>)
}

extension FeatureInterpreter {

  func update(_ features: Feature?..., requireAll: Bool = true, withValue value: V?) {
    let filtered: [Feature] = features.flatMap { $0 }
    if let value = value,
       !requireAll || features.count == filtered.count {
      let collection: FeatureCollection = FeatureCollection(features: filtered)
      state.value = produce(input: (value, collection))
    } else {
      state.value = nil
    }
  }

  func produce(input: (V, FeatureCollection)) -> (T, Feature)? {
    guard let vector = getVector(collection: input.1) else {
      return nil
    }
    let value = interpret(input: input.0, output: vector)
    guard let state = value.0 else {
      return nil
    }

    let header: [String] = getHeader(collection: input.1)
    let feature: Feature = toFeature(vector, header: header, date: input.1.created, association: value.1)
    let validationData: [Double]? = getValidationData(input: input.0)
    let log = InterpreterLog(name: name, created: feature.created, input: input.1, output: feature, validationData: validationData)

    var update = SketchUpdate<InterpreterLog>()
    update.added.insert(log)
    sync(update: update)
    save(update: update)

    return (state, feature)
  }

  func getHeader(collection: FeatureCollection) -> [String] {
    return header
  }

  func getVector(collection: FeatureCollection) -> [Double]? {
    return collection.getVector()
  }

  func getValidationData(input: V) -> [Double]? {
    return nil
  }

  func sync(update: SketchUpdate<InterpreterLog>) {}

  func save(update: SketchUpdate<InterpreterLog>) {}
}

extension FeatureInterpreter where Self: InterpreterLogSyncer {

  func sync(update: SketchUpdate<InterpreterLog>) {
    syncer?.write(update: update)
  }
}

extension FeatureInterpreter where Self: InterpreterLogValidator {

  func save(log: InterpreterLog) {
    var logs: [InterpreterLog] = storage?.retrieveObject(forKey: interpreterLogStorageKey) ?? []
    logs.append(log)
    try? storage?.store(object: logs, withKey: interpreterLogStorageKey)
  }

  func validate(with actual: R) {
    let logs: [InterpreterLog] = storage?.retrieveObject(forKey: interpreterLogStorageKey) ?? []
    let validatedLogs = validate(logs: logs, with: actual)

    var syncUpdate = SketchUpdate<InterpreterLog>()
    for log in validatedLogs {
      syncUpdate.changed.insert(log)
    }

    // Sync corrected logs
    sync(update: syncUpdate)

    // Delete existing logs from local storage.
    try? storage?.deleteObject(withKey: interpreterLogStorageKey)
  }
}

extension FeatureInterpreter where Self: NeuralNet {

  func getVector(collection: FeatureCollection) -> [Double]? {
    let input = collection.getVector(mask: configuration.mask)
    let result = model.predict(input: [input])
    return result.last
  }
}

extension FeatureInterpreter where Self: NeuralNet, Self: InterpreterLogValidator {

  func getTrainingData(fromValidatedLogs logs: [InterpreterLog]) -> (inputs: [[Double]], targets: [[Double]]) {
    var inputs: [[Double]] = []
    var targets: [[Double]] = []
    for log in logs {
      guard let output = log.output else { continue }
      inputs.append(log.input.getVector(mask: configuration.mask.flatMap { $0 }))
      targets.append(log.correction?.vector ?? output.vector)
    }
    return (inputs, targets)
  }
}
