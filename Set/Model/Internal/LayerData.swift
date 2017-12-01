import Foundation

internal struct LayerData: Codable {
  let name: String
  let id: String
  let weights: [[Double]]?
  let order: Int
  let version: Int
}

extension LayerData: Equatable {
  static func ==(lhs: LayerData, rhs: LayerData) -> Bool {
    if let lWeights = lhs.weights, let rWeights = rhs.weights {
      let equalWeights = NSArray(array: lWeights).isEqual(to: rWeights)
      if !equalWeights {
        return false
      }
    } else if (lhs.weights != nil && rhs.weights == nil) || (lhs.weights == nil && rhs.weights != nil) {
      return false
    }
    return rhs.name == lhs.name
      && rhs.id == lhs.id
      && rhs.order == lhs.order
      && rhs.version == lhs.version
  }
}
