import Foundation
import RxSwift

extension Variable where Element == SketchUpdate<InterpreterLog>? {
    func filterAndShare() -> Observable<SketchUpdate<InterpreterLog>> {
        return self.asObservable().filter { $0 != nil }.map { $0! }.share()
    }
}

