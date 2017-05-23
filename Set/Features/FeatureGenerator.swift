import Foundation

internal struct FeatureGenerator<T> {
  let name: String
  let data: T

  func feature() -> SetFeature {
    fatalError("Must override")
  }
}

extension FeatureGenerator where T == Date {
  func feature() -> SetFeature {
    return SetFeature(name: name,
                      created: Date(),
                      header: ["date"],
                      values: [String(data.milliseconds)],
                      vector: data.encode().map { Float($0)})
  }
}

extension FeatureGenerator where T == (String, SetTransitionState.StateType) {
  func feature() -> SetFeature {
    return SetFeature(name: name,
                      created: Date(),
                      header: ["id", "known"],
                      values: [data.0, String(data.1 == .known)],
                      vector: [Float(data.1 == .known ? 1: 0)])
  }
}

extension FeatureGenerator where T == (Durations, String, Double) {
  func feature() -> SetFeature {
    return SetFeature(name: name,
                      created: Date(),
                      header: ["id", "duration"],
                      values: [data.1, String(data.2)],
                      vector: data.0.encode(forStateId: data.1, currentDuration: data.2).map { Float($0) })
  }
}

extension FeatureGenerator where T == (Occurrences, String, Date) {
  func feature() -> SetFeature {
    return SetFeature(name: name,
                      created: Date(),
                      header: ["id", "date"],
                      values: [data.1, String(data.2.milliseconds)],
                      vector: data.0.encode(forStateId: data.1, date: data.2).map { Float($0) })
  }
}
