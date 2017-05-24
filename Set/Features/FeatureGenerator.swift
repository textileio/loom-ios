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
                      values: [data.timeIntervalSince1970],
                      vector: data.encode().map { Float($0) })
  }
}

extension FeatureGenerator where T == Bool {
  func feature() -> SetFeature {
    return SetFeature(name: name,
                      created: Date(),
                      header: ["bool"],
                      values: [data ? 1.0: 0.0],
                      vector: [Float(data ? 1.0: 0.0)])
  }
}

extension FeatureGenerator where T == (Durations, String, Double) {
  func feature() -> SetFeature {
    let bins = [0.0, 900.0, 3600.0, 28800.0, 57600.0]
    let encoded = data.0.encode(forStateId: data.1, currentDuration: data.2, bins: bins)
    return SetFeature(name: name,
                      created: Date(),
                      header: bins.map { String($0) },
                      values: encoded.0,
                      vector: encoded.1.map { Float($0) })
  }
}

extension FeatureGenerator where T == (Occurrences, String, Date) {
  func feature() -> SetFeature {
    let bins = [0.0, 900.0, 3600.0, 28800.0, 57600.0, 86400.0]
    let encoded = data.0.encode(forStateId: data.1, atDate: data.2, bins: bins)
    return SetFeature(name: name,
                      created: Date(),
                      header: ["date"],
                      values: encoded.0,
                      vector: encoded.1.map { Float($0) })
  }
}
