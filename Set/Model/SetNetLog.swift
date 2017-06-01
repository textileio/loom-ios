import Foundation

internal struct SetNetLog: Sketchable {
  let name: String
  let created: Date
  let input: SetFeatureCollection
  let output: SetFeature?
  let correction: SetFeature?
  let id: String

  public var hashValue: Int {
    return id.hashValue
  }

  init(name: String, created: Date, input: SetFeatureCollection, output: SetFeature? = nil, correction: SetFeature? = nil, id: String = UUID().uuidString) {
    self.name = name
    self.created = created
    self.input = input
    self.output = output
    self.correction = correction
    self.id = id
  }

  func add(correction: SetFeature) -> SetNetLog {
    return SetNetLog(name: self.name, created: self.created, input: self.input, output: self.output, correction: correction, id: self.id)
  }
}

// MARK: Hashable

/// Hashable: Equal operator
internal func == (lhs: SetNetLog, rhs: SetNetLog) -> Bool {
  return lhs.id == rhs.id
}

/// Hashable: Not-equal operator
internal func != (lhs: SetNetLog, rhs: SetNetLog) -> Bool {
  return !(lhs.id == rhs.id)
}
