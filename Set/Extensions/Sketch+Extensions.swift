import Sketches
import RxSwift

extension Sketch {
  func add(_ input: T) -> Observable<SketchUpdate<C>> {
    return Observable.just(self.add(input))
  }
}
