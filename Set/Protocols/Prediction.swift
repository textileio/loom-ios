import Foundation
import RxSwift

internal protocol Prediction: Updatable {
  associatedtype T
  var prediction: Variable<T?> { get }
}
