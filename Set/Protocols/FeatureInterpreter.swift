import Foundation
import RxSwift

internal protocol InterpreterLogSyncer {
  var logs: Observable<SketchUpdate<InterpreterLog>> { get }
  var latestLog: Variable<SketchUpdate<InterpreterLog>?> { get }
}

internal protocol InterpreterLogValidator {
  var updates: Observable<SketchUpdate<InterpreterLog>> { get }
  var latestUpdate: Variable<SketchUpdate<InterpreterLog>?> { get }
}

internal protocol FeatureInterpreter: FeatureProducer {
  associatedtype V
  typealias I = (V, FeatureCollection)
  func interpret(input: V, output: [Double]) -> (T?, String?)
  func sync(log: InterpreterLog)
  func save(log: InterpreterLog)
}

extension FeatureInterpreter where E == (T, Feature), I == (V, FeatureCollection) {

  func input(_ input: Observable<V?>, features: Observable<Feature?>..., disposedBy: DisposeBag) -> Self {
    Observable.combineLatest(features)
      .withLatestFrom(input) { $0 }
      .filter { features, input in
        // Ensure all features are from the same tick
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
      .map { [weak self] features, input -> (T, Feature)? in
        let filtered: [Feature] = features.flatMap { $0 }
        guard let `self` = self,
              let input = input,
              features.count == filtered.count
          else {
          return nil
        }
        let tickId: String = filtered.first?.tickId ?? UUID().uuidString
        let collection: FeatureCollection = FeatureCollection(features: filtered, id: tickId)
        return self.produce(input: (input, collection))
      }
      .bind(to: state)
      .disposed(by: disposedBy)
    return self
  }
}

extension FeatureInterpreter where E == (T, Feature), I == (V, FeatureCollection), Self: NeuralNet {

  func produce(input: (V, FeatureCollection)) -> (T, Feature)? {
    guard let vector = execute(collection: input.1) else {
      return nil
    }
    let value = interpret(input: input.0, output: vector)
    guard let state = value.0 else {
      return nil
    }

    let feature: Feature = toFeature(vector, date: input.1.created, association: value.1, tickId: input.1.id)
    let log = InterpreterLog(name: name, created: feature.created, input: input.1, output: feature)

    sync(log: log)
    save(log: log)

    return (state, feature)
  }

  func sync(log: InterpreterLog) {}
  func save(log: InterpreterLog) {}
}

extension FeatureInterpreter where E == (T, Feature), I == (V, FeatureCollection), Self: NeuralNet, Self: InterpreterLogSyncer {

  func sync(log: InterpreterLog) {
    var update = SketchUpdate<InterpreterLog>()
    update.added.insert(log)
    latestLog.value = update
  }
}

extension FeatureInterpreter where E == (T, Feature), I == (V, FeatureCollection), Self: NeuralNet, Self: InterpreterLogValidator {

  func save(log: InterpreterLog) {
    var update = SketchUpdate<InterpreterLog>()
    update.added.insert(log)
    latestUpdate.value = update
  }
}