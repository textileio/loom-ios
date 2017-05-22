import Foundation

internal typealias FeatureVector = [Float]

internal struct SetFeature {
  let type: FeatureTypes
  let created: Date
  let header: [String]
  let values: [String]
  let vector: FeatureVector
}
