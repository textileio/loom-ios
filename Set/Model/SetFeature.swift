import Foundation

internal typealias FeatureVector = [Float]

internal struct SetFeature {
  let name: String
  let created: Date
  let header: [String]
  let values: [String]
  let vector: FeatureVector
}
