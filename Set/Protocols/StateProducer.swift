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
    if let input = input.value {
      state.value = produce(input: input)
    } else {
      state.value = nil
    }
  }
}
