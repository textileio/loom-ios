import Foundation

internal struct InterpreterLog: Sketchable, Codable {
  let id: String
  let name: String
  let created: Date
  let input: FeatureCollection
  let output: Feature?
  let validationData: [Double]?
  let validated: Bool
  let correction: Feature?

  public var hashValue: Int {
    return id.hashValue
  }

  init(id: String = UUID().uuidString, name: String, created: Date, input: FeatureCollection, output: Feature? = nil, validationData: [Double]? = nil, validated: Bool = false, correction: Feature? = nil) {
    self.id = id
    self.name = name
    self.created = created
    self.input = input
    self.output = output
    self.validationData = validationData
    self.validated = validated
    self.correction = correction
  }

  func validate(correction: Feature? = nil) -> InterpreterLog {
    return InterpreterLog(id: self.id, name: self.name, created: self.created, input: self.input, output: self.output, validated: true, correction: correction)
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
