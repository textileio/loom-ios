import Foundation

internal struct OptimizerData: Codable {
  let name: String
  let iterations: Int
  let cache: [[[[Double]]]]
  let version: Int
}

extension OptimizerData: Equatable {
  static func ==(lhs: OptimizerData, rhs: OptimizerData) -> Bool {
    return NSArray(array: lhs.cache).isEqual(to: rhs.cache)
      && lhs.name == rhs.name
      && lhs.iterations == rhs.iterations
      && lhs.version == rhs.version
  }
}
