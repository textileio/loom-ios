import Foundation
import RxSwift

internal protocol Interpreter {
    var logs: [InterpreterLog] { get set }
    var inputVectorLength: Int { get }
    var vectorMask: [Int] { get }
    var config: InterpreterConfiguration { get }
    var localLogUpdates: Observable<SketchUpdate<InterpreterLog>> { get }
    var latestLocalLogUpdate: Variable<SketchUpdate<InterpreterLog>?> { get }
    var remoteLogUpdates: Observable<SketchUpdate<InterpreterLog>> { get }
    var latestRemoteLogUpdate: Variable<SketchUpdate<InterpreterLog>?> { get }
    func execute(collection: SetFeatureCollection) -> InterpreterLog?
    func feed(collection: SetFeatureCollection) -> SetFeature?
    func validate(value: Double, date: Date, association: String?)
}