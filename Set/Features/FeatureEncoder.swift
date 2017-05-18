import Foundation

/**
 Encode categorical integer features using a one-hot scheme.

 The input should be the number of categories, denoting the range of
 values that can be taken on by the categorical (discrete) features.
 It is assumed that output features take on values in the range
 [0, labelCount). This encoding is needed for feeding categorical
 data to many neural networks and other estimators.
 */
class FeatureEncoder {

  /// Internal categorical label count
  let labelCount: Int

  /**
   Initializes a one-hot encoder class.

   - Parameters:
   - labelCount: Number of values per feature (i.e., the total number
   of categories)
   - Returns: OnehotEncoder
   */
  init(labelCount: Int) {
    self.labelCount = labelCount
  }

  /**
   Transform labels using one-hot encoding.

   Encodes a integer (label) array to its (possibly multiple) binary
   one-hot encoding form, returning an array of 1s and 0s, with 1s
   associated with presense of the particular label.

   - Parameters:
   - labels: List of integer labels to one-hot encode.
   - Returns: List of length labelCount with one-hot (binary) encoded values.
   */
  func encode(_ labels: [Int]) -> [Float] {
    var result = [Int]()
    for label in 0..<labelCount {
      result.append(labels.contains(label) ? 1 : 0)
    }
    return result.map { Float($0) }
  }
  /// TODO: Add reverse method?
}
