import Foundation

internal struct SetPrediction<T> {
  let name: String
  let value: T
  let association: String
  let groupId: String
  let created: Date
  let validation: Bool
}
