import Foundation

/// Encode numeric data into categorical integers based on break points.
internal final class BinEncoder {

  /// Internal list of break points
  let breaks: [Double]

  /**
   Initializes a bin encoder class.

   - Parameters:
   - breaks: Break points at which to specify 'bin' edges.
   - Returns: BinEncoder
   */
  init(breaks: [Double]) {
    self.breaks = breaks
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
  func encode(_ value: Double) -> Int {
    return breaks.binarySearch{$0 <= value}
  }
  /// TODO: Add reverse method?
}
