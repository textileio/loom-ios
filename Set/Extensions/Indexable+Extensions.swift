import Foundation

extension Collection {
  /// Finds such index N that predicate is true for all elements up to
  /// but not including the index N, and is false for all elements
  /// starting with index N.
  /// Behavior is undefined if there is no such N.
  /// From http://stackoverflow.com/a/40226976/1256988
  /// Note: Assumes input is pre-sorted
  func binarySearch(_ predicate: (Self._Element) -> Bool) -> Self.Index {
    var low = startIndex
    var high = endIndex
    while low != high {
      let mid = index(low, offsetBy: distance(from: low, to: high)/2)
      if predicate(self[mid]) {
        low = index(after: mid)
      } else {
        high = mid
      }
    }
    return low
  }
}

extension Collection where Indices.Iterator.Element == Index {

  // Returns the element at the specified index if it is within bounds, otherwise nil.
  subscript (safe index: Index) -> Generator.Element? {
    return indices.contains(index) ? self[index] : nil
  }
}
