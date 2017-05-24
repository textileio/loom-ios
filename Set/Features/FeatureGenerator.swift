import Foundation

internal struct FeatureGenerator {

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

  static func feature(fromDurationsSketch sketch: Durations, placeId id: String, duration: Double, name: String) -> SetFeature {
    let bins = [0.0, 900.0, 3600.0, 28800.0, 57600.0]
    let encoded = sketch.encode(id: id, duration: duration, bins: bins)
    return SetFeature(name: name,
                      created: Date(),
                      header: bins.map { String($0) },
                      values: encoded.0,
                      vector: encoded.1.map { Float($0) },
                      version: 1)
  }

  static func feature(fromOccurrencesSketch sketch: Occurrences, placeId id: String, date: Date, name: String) -> SetFeature {
    let bins = [0.0, 900.0, 3600.0, 28800.0, 57600.0, 86400.0]
    let encoded = sketch.encode(id: id, date: date, bins: bins)
    return SetFeature(name: name,
                      created: Date(),
                      header: ["date"],
                      values: encoded.0,
                      vector: encoded.1.map { Float($0) },
                      version: 1)
  }

}
