import Foundation

internal struct BasicFeatureGenerator {

  /**
   SetFeature Generator: Feature that encodes a given time into a 38-length array of one-hot encoded categoricals.
   - returns: [Double] 38 count in size
   The first 12 values encode the month (where Jan is 0), the next 7 encode the weekday (where Sun is 0), the next 12
   encode the clock-face hour, with midnight and noon being 0, the next two encode AM/PM (with AM being 0), and the
   final 6 encode 10-minute intervals of the hour. e.g. [0.0, 1.0, 0.0, 0.0, 0.0, 0.0] indicates 20 mins past the hour.
   */
  static func feature(fromDate date: Date, name: String, association: String? = nil) -> SetFeature? {
    return SetFeature(name: name,
                      created: Date(),
                      header: ["date"],
                      values: [date.timeIntervalSince1970],
                      vector: date.encode().map { Double($0) },
                      version: 1,
                      association: association)
  }

  /**
   SetFeature Generator: Feature that encodes a given Boolean into a length-one indicator array.
   - returns: [Double] 1 count in size.
   e.g. [1.0] indicates true, and [0.0] indicates false
   */
  static func feature(fromBool bool: Bool, name: String, association: String? = nil) -> SetFeature? {
    return SetFeature(name: name,
                      created: Date(),
                      header: ["bool"],
                      values: [bool ? 1.0: 0.0],
                      vector: [bool ? 1.0: 0.0],
                      version: 1,
                      association: association)
  }
  /**
   A 'pass-through' SetFeature that simply passes through an array of doubles as a SetFeature.
   - returns: [Double] double.count in size.
   */
  static func feature(fromDoubles doubles: [Double], name: String, version: Int = 1, header: [String]? = nil, association: String? = nil) -> SetFeature? {
    return SetFeature(name: name,
                      created: Date(),
                      header: header ?? ["double"],
                      values: doubles,
                      vector: doubles,
                      version: version,
                      association: association)
  }
}
