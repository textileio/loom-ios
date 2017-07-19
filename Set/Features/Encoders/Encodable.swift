import Foundation

protocol Encodable {
  var length: Int { get }
  var hotBinIndex: Int { get }
  func encode() -> FeatureVector
}

protocol EncodableEnum: Encodable {
  associatedtype T
  var value: T { get }
}

extension EncodableEnum where T == Int {

  var hotBinIndex: Int {
    return value
  }

  func encode() -> FeatureVector {
    var vector = [Double](repeating: 0.0, count: length)
    for (i, _) in vector.enumerated() where i == value {
      vector[i] = 1.0
    }
    return vector
  }

}