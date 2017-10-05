import Foundation

internal protocol StateProducer: class {
  associatedtype E
  associatedtype I
  var name: String { get }
  var state: Variable<E?> { get }
  func produce(input: I) -> E?
}

extension StateProducer {

  func update(_ input: Variable<I?>) {
    guard let input = input.value else {
      return
    }
    state.value = produce(input: input)
  }
}
