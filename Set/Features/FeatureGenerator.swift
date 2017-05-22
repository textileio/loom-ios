import Foundation

internal struct FeatureGenerator<T> {
  let type: FeatureTypes
  let value: T

  func feature() -> SetFeature {
    fatalError("Must override")
  }
}

extension FeatureGenerator where T == Date {
  func feature() -> SetFeature {
    return SetFeature(type: type,
                      created: Date(),
                      header: ["date"],
                      values: [String(value.timeIntervalSince1970)],
                      vector: value.encode().map { Float($0)})
  }
}

extension FeatureGenerator where T == (String, SetTransitionState.StateType) {
  func feature() -> SetFeature {
    return SetFeature(type: type,
                      created: Date(),
                      header: ["id", "known"],
                      values: [value.0, String(value.1 == .known)],
                      vector: [Float(value.1 == .known ? 1: 0)])
  }
}

extension FeatureGenerator where T == (Durations, String, Double) {
  func feature() -> SetFeature {
    return SetFeature(type: type,
                      created: Date(),
                      header: ["id", "duration"],
                      values: [value.1, String(value.2)],
                      vector: value.0.encode(forStateId: value.1, currentDuration: value.2).map { Float($0) })
  }
}

extension FeatureGenerator where T == (Occurrences, String, Date) {
  func feature() -> SetFeature {
    return SetFeature(type: type,
                      created: Date(),
                      header: ["id", "date"],
                      values: [value.1, String(value.2.timeIntervalSince1970)],
                      vector: value.0.encode(forStateId: value.1, date: value.2).map { Float($0) })
  }
}
