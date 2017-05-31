import Foundation

internal struct SetNetLog {
  let name: String
  let created: Date
  let input: SetFeatureCollection
  let output: SetFeature?
  let correction: SetFeature?

  init(name: String, created: Date, input: SetFeatureCollection, output: SetFeature? = nil, correction: SetFeature? = nil) {
    self.name = name
    self.created = created
    self.input = input
    self.output = output
    self.correction = correction
  }

  func add(correction: SetFeature) -> SetNetLog {
    return SetNetLog(name: self.name, created: self.created, input: self.input, output: self.output, correction: correction)
  }
}
