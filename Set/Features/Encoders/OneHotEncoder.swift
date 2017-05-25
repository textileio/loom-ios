import Foundation

internal struct OneHotEncoder {

  /**
   Transform labels using one-hot encoding.

   Encodes a integer (label) array to its (possibly multiple) binary
   one-hot encoding form, returning an array of 1s and 0s, with 1s
   associated with presense of the particular label.

   - Parameters:
   - labels: List of integer labels to one-hot encode.
   - count: Number of values per feature (i.e., the total number of categories)
   - Returns: List of length labelCount with one-hot (binary) encoded values.
   */
  static func encode(labels: [Int], count: Int) -> [Int] {
    var result = [Int]()
    for label in 0..<count {
      result.append(labels.contains(label) ? 1 : 0)
    }
    return result
  }

  /**
   Transform numeric values using bin encoding.

   Encodes a double to its bin, returning an integer value denoting the bin
   to which the double should be placed (hashed). Values less than each
   break point are encoded as within 'bin' from [index-1, index).

   - Parameters:
   - value: Double for which the bin index is required.
   - Returns: Integer of bin index
   */
  static func encode(value: Double, breaks: [Double]) -> Int {
    return breaks.binarySearch{$0 <= value}
  }

}
