import Foundation

internal struct BasicFeatureGenerator {

  static func feature(fromDate date: Date, name: String, association: String? = nil) -> SetFeature {
    return SetFeature(name: name,
                      created: Date(),
                      header: ["date"],
                      values: [date.timeIntervalSince1970],
                      vector: date.encode().map { Float($0) },
                      version: 1,
                      association: association)
  }

  static func feature(fromBool bool: Bool, name: String, association: String? = nil) -> SetFeature {
    return SetFeature(name: name,
                      created: Date(),
                      header: ["bool"],
                      values: [bool ? 1.0: 0.0],
                      vector: [Float(bool ? 1.0: 0.0)],
                      version: 1,
                      association: association)
  }

  static func feature(fromDoubles doubles: [Double], name: String, association: String? = nil, header: [String]?) -> SetFeature {
    return SetFeature(name: name,
                      created: Date(),
                      header: header ?? ["double"],
                      values: doubles,
                      vector: doubles.map{ Float($0) },
                      version: 1,
                      association: association)
  }
}
