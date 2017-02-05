import Foundation
import RxSwift
import Sketches

protocol SketchSketch {
  // swiftlint:disable type_name
  /// Input type
  associatedtype T
  /// Centroid type
  associatedtype C: Sketchable
  /// Centroid type
  associatedtype CC: Sketchable
  // swiftlint:enable type_name

  /// Adds an input to the sketch
  func add(_ input: T) -> (SketchUpdate<C>, SketchUpdate<CC>)

  /// Returns a Observerable representation of add()
  func add(_ input: T) -> Observable<(SketchUpdate<C>, SketchUpdate<CC>)>
}

extension SketchSketch {
  func add(_ input: T) -> Observable<(SketchUpdate<C>, SketchUpdate<CC>)> {
    return Observable.just(self.add(input))
  }
}
