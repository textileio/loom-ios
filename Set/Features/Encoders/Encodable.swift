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
    return Array(repeating: 0, count: length).map { value == $0 ? 1 : 0 }
  }

}