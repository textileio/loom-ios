import Foundation

internal struct SetLayerData {
  let name: String
  let order: Int
  let version: Int
  let inputSize: Int
  let weights: [[Double]]?
  let id: String
}
