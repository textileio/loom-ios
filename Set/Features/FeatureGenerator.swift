import Foundation

struct FeatureGenerator<T> {
  let name: String
  let value: T

  func feature() -> SetFeature {
    fatalError("Must override")
  }
}

extension FeatureGenerator where T == Date {
  func feature() -> SetFeature {
    return SetFeature(name: name,
                      updated: Date(),
                      value: String(value.timeIntervalSince1970),
                      vector: value.encode().map { Float($0)})
  }
}

extension FeatureGenerator where T == Bool {
  func feature() -> SetFeature {
    return SetFeature(name: name,
                      updated: Date(),
                      value: String(value),
                      vector: [Float(value ? 1: 0)])
  }
}

extension FeatureGenerator where T == (Durations, String, Double) {
  func feature() -> SetFeature {
    return SetFeature(name: name,
                      updated: Date(),
                      value: String(value.2),
                      vector: value.0.encode(forStateId: value.1, currentDuration: value.2).map { Float($0) })
  }
}

extension FeatureGenerator where T == (Occurrences, String, Date) {
  func feature() -> SetFeature {
    return SetFeature(name: name,
                      updated: Date(),
                      value: String(value.2.timeIntervalSince1970),
                      vector: value.0.encode(forStateId: value.1, date: value.2).map { Float($0) })
  }
}
