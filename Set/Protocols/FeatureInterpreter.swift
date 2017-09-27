import Foundation
import RxSwift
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
  typealias I = (V, FeatureCollection)
  func initialize(with featureState: FeatureState, disposedBy: DisposeBag)
  func interpret(input: V, output: [Double]) -> (T?, String?)
  func getVector(withCollection collection: FeatureCollection) -> [Double]?
  func getValidationData(input: V) -> [Double]?
  func sync(update: SketchUpdate<InterpreterLog>)
  func save(update: SketchUpdate<InterpreterLog>)
}

extension FeatureInterpreter where E == (T, Feature), I == (V, FeatureCollection) {

  func input(_ drivers: Observable<Feature?>..., withValue value: Observable<V?>, requireAllDrivers: Bool = true, disposedBy: DisposeBag) {
    Observable.combineLatest(drivers)
      .withLatestFrom(value) { $0 }
      .filter { [weak self] features, _ in
        self?.fromSameTick(features) ?? false
      }
      .map { [weak self] features, value -> (T, Feature)? in
        let filtered: [Feature] = features.flatMap { $0 }
        guard let `self` = self,
              let value = value,
              !requireAllDrivers || features.count == filtered.count else {
          return nil
        }
        let tickId: String = filtered.first?.tickId ?? UUID().uuidString
        let collection: FeatureCollection = FeatureCollection(features: filtered, id: tickId)
        return self.produce(input: (value, collection))
      }
      .bind(to: state)
      .disposed(by: disposedBy)
  }

  func input(_ driver: Observable<V?>, withRequiredFeatures features: Observable<Feature?>..., disposedBy: DisposeBag) {
    driver.asObservable()
      .withLatestFrom(Observable.combineLatest(features)) { $0 }
      .map { [weak self] driver, features -> (T, Feature)? in
        let filtered: [Feature] = features.flatMap { $0 }
        guard let driver = driver,
              features.count == filtered.count else {
          return nil
        }
        let collection: FeatureCollection = FeatureCollection(features: filtered)
        return self?.produce(input: (driver, collection))
      }
      .bind(to: state)
      .disposed(by: disposedBy)
  }

  // Returns whether or not all features are from the same tick
  func fromSameTick(_ features: [Feature?]) -> Bool {
    let filtered: [Feature] = features.flatMap { $0 }
    guard filtered.count > 0 else {
      return true
    }
    guard let tickId: String = filtered.first?.tickId,
          filtered.first(where: { $0.tickId != tickId }) == nil else {
      return false
    }
    return true
  }

  func produce(input: (V, FeatureCollection)) -> (T, Feature)? {
    guard let vector = getVector(withCollection: input.1) else {
      return nil
    }
    let value = interpret(input: input.0, output: vector)
    guard let state = value.0 else {
      return nil
    }

    let feature: Feature = toFeature(vector, date: input.1.created, association: value.1, tickId: input.1.id)
    let validationData: [Double]? = getValidationData(input: input.0)
    let log = InterpreterLog(name: name, created: feature.created, input: input.1, output: feature, validationData: validationData)

    var update = SketchUpdate<InterpreterLog>()
    update.added.insert(log)
    sync(update: update)
    save(update: update)

    return (state, feature)
  }

  func getVector(withCollection collection: FeatureCollection) -> [Double]? {
    return collection.toVector()
  }

  func getValidationData(input: V) -> [Double]? {
    return nil
  }

  func sync(update: SketchUpdate<InterpreterLog>) {}

  func save(update: SketchUpdate<InterpreterLog>) {}
}

extension FeatureInterpreter where E == (T, Feature), I == (V, FeatureCollection), Self: InterpreterLogSyncer {

  func sync(update: SketchUpdate<InterpreterLog>) {
    latestLog.value = update
  }
}

extension FeatureInterpreter where E == (T, Feature), I == (V, FeatureCollection), Self: InterpreterLogValidator {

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

extension FeatureInterpreter where E == (T, Feature), I == (V, FeatureCollection), Self: NeuralNet, Self: InterpreterLogValidator {

  func getVector(withCollection collection: FeatureCollection) -> [Double]? {
    let input = collection.toVector(withMask: configuration.mask)
    let result = model.predict(input: [input])
    return result.last
  }

  func getTrainingData(fromValidatedLogs logs: [InterpreterLog]) -> (inputs: [[Double]], targets: [[Double]]) {
    var inputs: [[Double]] = []
    var targets: [[Double]] = []
    for log in logs {
      guard let output = log.output else { continue }
      inputs.append(log.input.toVector(withMask: configuration.mask.flatMap { $0 }))
      targets.append(log.correction?.vector ?? output.vector)
    }
    return (inputs, targets)
  }
}
