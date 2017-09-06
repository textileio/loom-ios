import Foundation
import RxSwift

internal protocol Interpreter {
  associatedtype C: InterpreterConfiguration
  var config: C { get }

  var inputVectorLength: Int { get }
  var vectorMask: [Int] { get }

  var logs: [InterpreterLog] { get }
  var localLogUpdates: Observable<SketchUpdate<InterpreterLog>> { get }
  var latestLocalLogUpdate: Variable<SketchUpdate<InterpreterLog>?> { get }
  var remoteLogUpdates: Observable<SketchUpdate<InterpreterLog>> { get }
  var latestRemoteLogUpdate: Variable<SketchUpdate<InterpreterLog>?> { get }

  func execute(collection: FeatureCollection) -> InterpreterLog?
  func feed(collection: FeatureCollection) -> Feature?
  func validate(value: Double, date: Date, association: String?)
}
