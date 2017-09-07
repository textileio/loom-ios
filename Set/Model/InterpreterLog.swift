import Foundation

internal struct InterpreterLog: Sketchable {
  let name: String
  let created: Date
  let input: FeatureCollection
  let output: Feature?
  let validated: Bool
  let correction: Feature?
  let id: String

  public var hashValue: Int {
    return id.hashValue
  }

  init(name: String, created: Date, input: FeatureCollection, output: Feature? = nil, validated: Bool = false, correction: Feature? = nil, id: String = UUID().uuidString) {
    self.name = name
    self.created = created
    self.input = input
    self.output = output
    self.validated = validated
    self.correction = correction
    self.id = id
  }

  func validate(correction: Feature? = nil) -> InterpreterLog {
    return InterpreterLog(name: self.name, created: self.created, input: self.input, output: self.output, validated: true, correction: correction, id: self.id)
  }
}

// MARK: Hashable

/// Hashable: Equal operator
internal func == (lhs: InterpreterLog, rhs: InterpreterLog) -> Bool {
  return lhs.id == rhs.id
}

/// Hashable: Not-equal operator
internal func != (lhs: InterpreterLog, rhs: InterpreterLog) -> Bool {
  return !(lhs.id == rhs.id)
}
