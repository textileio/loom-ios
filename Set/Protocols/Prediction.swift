import Foundation

internal protocol Prediction: Updatable {
  associatedtype T
  var prediction: Variable<T?> { get }
}
