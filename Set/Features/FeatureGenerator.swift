import Foundation

internal struct BasicFeatureGenerator {

  static func feature(fromDate date: Date, name: String) -> SetFeature {
    return SetFeature(name: name,
                      created: Date(),
                      header: ["date"],
                      values: [date.timeIntervalSince1970],
                      vector: date.encode().map { Float($0) },
                      version: 1)
  }

  static func feature(fromBool bool: Bool, name: String) -> SetFeature {
    return SetFeature(name: name,
                      created: Date(),
                      header: ["bool"],
                      values: [bool ? 1.0: 0.0],
                      vector: [Float(bool ? 1.0: 0.0)],
                      version: 1)
  }

}
