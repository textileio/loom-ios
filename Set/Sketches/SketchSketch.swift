import Foundation
import RxSwift
import Sketches

public protocol SketchSketch {
  // swiftlint:disable type_name
  /// Input type
  associatedtype T
  /// Centroid type
  associatedtype C: Hashable
  /// Centroid centroid type
  associatedtype CC: Hashable
  // swiftlint:enable type_name

  /// Adds an input to the sketch
  func add(_ input: T) -> (SketchUpdate<C>, SketchUpdate<CC>)

  /// Returns a Observerable representation of add()
  func add(_ input: T) -> Observable<(SketchUpdate<C>, SketchUpdate<CC>)>
}

public extension SketchSketch {
  func add(_ input: T) -> Observable<(SketchUpdate<C>, SketchUpdate<CC>)> {
    return Observable.just(self.add(input))
  }
}
