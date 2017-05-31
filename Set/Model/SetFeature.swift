import Foundation

internal typealias FeatureVector = [Float]

internal struct SetFeature {
  let name: String
  let created: Date
  let header: [String]
  let values: [Double]
  let vector: FeatureVector
  let version: Int
  let association: String?
}
