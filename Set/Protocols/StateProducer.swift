import Foundation

internal protocol StateProducer: class {
  associatedtype E
  associatedtype I
  var name: String { get }
  var state: Variable<E?> { get }
  func produce(input: I) -> E?
}
