import Foundation
import RxSwift
import RealmSwift

internal struct DummyInterpreter: FeatureInterpreter, InterpreterLogSyncer {
  typealias T = Void
  typealias V = Void

  let name = "dummyInterpreter"

  lazy private(set) var logs: Observable<SketchUpdate<InterpreterLog>> = self.latestLog.filterAndShare()
  let latestLog: Variable<SketchUpdate<InterpreterLog>?> = Variable(nil)

  let header: [String] {
    return FeatureState(instance: SetSDK.instance).all.map { $0.header }
  }

  func interpret(input: Void, output: [Double]) {
    let collection = FeatureState(instance: SetSDK.instance).all.map { $0.state.value.1 }
    let log = InterpreterLog(name: "dummy_interpreter", created: now, input: collection)
    let update: SketchUpdate<InterpreterLog> = SketchUpdate()
    update.added.update(with: log)
    sync(update: update)
  }

  func getVector(withCollection collection: FeatureCollection) -> [Double]? {
    return collection.toVector()
  }

  func sync(update: SketchUpdate<InterpreterLog>) {
    latestLog.value = update
  }

}


