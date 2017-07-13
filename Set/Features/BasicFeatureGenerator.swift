import Foundation

internal struct BasicFeatureGenerator {

  static func feature(fromDate date: Date, name: String, association: String? = nil, changed: Bool? = nil) -> SetFeature? {
    return SetFeature(name: name,
                      created: Date(),
                      header: ["date"],
                      values: [date.timeIntervalSince1970],
                      vector: date.encode().map { Double($0) },
                      version: 1,
                      association: association,
                      changed: changed)
  }

  static func feature(fromBool bool: Bool, name: String, association: String? = nil, changed: Bool? = nil) -> SetFeature? {
    return SetFeature(name: name,
                      created: Date(),
                      header: ["bool"],
                      values: [bool ? 1.0: 0.0],
                      vector: [bool ? 1.0: 0.0],
                      version: 1,
                      association: association,
                      changed: changed)
  }

  static func feature(fromDoubles doubles: [Double], name: String, version: Int = 1, header: [String]? = nil, association: String? = nil, changed: Bool? = nil) -> SetFeature? {
    return SetFeature(name: name,
                      created: Date(),
                      header: header ?? ["double"],
                      values: doubles,
                      vector: doubles,
                      version: version,
                      association: association,
                      changed: changed)
  }
}
