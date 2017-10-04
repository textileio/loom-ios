import Foundation
import RealmSwift

internal protocol InterpreterLogSyncer {
  var logs: Observable<SketchUpdate<InterpreterLog>> { get }
  var latestLog: Variable<SketchUpdate<InterpreterLog>?> { get }
}

internal protocol InterpreterLogValidator {
  associatedtype R
  var realm: Realm? { get }
  var updates: Observable<SketchUpdate<InterpreterLog>> { get }
  var latestUpdate: Variable<SketchUpdate<InterpreterLog>?> { get }
  func validate(logs: [InterpreterLog], with actual: R) -> [InterpreterLog]
}

extension InterpreterLogValidator {

  func delete(logs: [InterpreterLog]) {
    var update = SketchUpdate<InterpreterLog>()
    for log in logs {
      update.removed.insert(log)
    }
    latestUpdate.value = update
  }
}

internal protocol FeatureInterpreter: FeatureProducer {
  associatedtype V
  func initialize(with featureState: FeatureState, disposedBy: DisposeBag)
  func interpret(input: V, output: [Double]) -> (T?, String?)
  func getHeader(collection: FeatureCollection) -> [String]
  func getVector(collection: FeatureCollection) -> [Double]?
  func getValidationData(input: V) -> [Double]?
  func sync(update: SketchUpdate<InterpreterLog>)
  func save(update: SketchUpdate<InterpreterLog>)
}

extension FeatureInterpreter where E == (T, Feature) {

  func input(_ features: Observable<Feature?>..., withValue value: Observable<V?>, disposedBy: DisposeBag) {
    Observable.combineLatest(features)
      .withLatestFrom(value) { ($0, $1) }
      .filter { [weak self] features, _ in
        self?.fromSameTick(features) ?? false
      }
      .map { [weak self] features, value -> (T, Feature)? in
        guard let input = self?.getInput(value, features) else {
          return nil
        }
        return self?.produce(input: input)
      }
      .filter { [weak self] state in
        return !(self?.state.value == nil && state == nil)
      }
      .bind(to: state)
      .disposed(by: disposedBy)
  }

  func input(_ value: Observable<V?>, withFeatures features: Observable<Feature?>..., disposedBy: DisposeBag) {
    value.asObservable()
      .withLatestFrom(Observable.combineLatest(features)) { ($0, $1) }
      .filter { [weak self] _, features in
        self?.fromSameTick(features) ?? false
      }
      .map { [weak self] value, features -> (T, Feature)? in
        guard let input = self?.getInput(value, features) else {
          return nil
        }
        return self?.produce(input: input)
      }
      .filter { [weak self] state in
        return !(self?.state.value == nil && state == nil)
      }
      .bind(to: state)
      .disposed(by: disposedBy)
  }

  func getInput(_ value: V?, _ features: [Feature?]) -> (V, FeatureCollection)? {
    let items: [Feature] = features.flatMap { $0 }
    guard let value = value,
          features.count == items.count else {
      return nil
    }
    let tickId: String = items.first?.tickId ?? UUID().uuidString
    let filtered: [Feature] = items.filter { !$0.placeHolder }
    let collection: FeatureCollection = FeatureCollection(id: tickId, features: filtered)
    return (value, collection)
  }

  func fromSameTick(_ features: [Feature?]) -> Bool {
    let filtered: [Feature] = features.flatMap { $0 }
    guard let tickId: String = filtered.first?.tickId else {
      return true
    }
    return filtered.first(where: { $0.tickId != tickId }) == nil
  }

  func produce(input: (V, FeatureCollection)) -> (T, Feature)? {
    tickId = input.1.id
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

extension FeatureInterpreter where E == (T, Feature), Self: InterpreterLogSyncer {

  func sync(update: SketchUpdate<InterpreterLog>) {
    latestLog.value = update
  }
}

extension FeatureInterpreter where E == (T, Feature), Self: InterpreterLogValidator {

  func save(update: SketchUpdate<InterpreterLog>) {
    latestUpdate.value = update
  }

  func validate(with actual: R) {
    let logs: [InterpreterLog] = realm?.objects(RealmInterpreterLog.self)
      .filter("name == %@", name)
      .map { InterpreterLog(persisted: $0) } ?? []
    let validatedLogs = validate(logs: logs, with: actual)

    var syncUpdate = SketchUpdate<InterpreterLog>()
    for log in validatedLogs {
      syncUpdate.changed.insert(log)
    }

    // Sync corrected logs
    sync(update: syncUpdate)

    // Delete existing logs from local storage.
    delete(logs: logs)
  }
}

extension FeatureInterpreter where E == (T, Feature), Self: NeuralNet, Self: InterpreterLogValidator {

  func getVector(collection: FeatureCollection) -> [Double]? {
    let input = collection.getVector(mask: configuration.mask)
    let result = model.predict(input: [input])
    return result.last
  }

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
