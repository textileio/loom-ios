import Foundation

internal protocol Encodable {
  var length: Int { get }
  var hotBinIndex: Int { get }
  func encode() -> [Double]
}

internal protocol EncodableEnum: Encodable {
  associatedtype T
  var value: T { get }
  static var header: [String] { get }
}

extension EncodableEnum where T == Int {

  var length: Int {
    return Self.header.count
  }
  var hotBinIndex: Int {
    return value
  }

  func encode() -> [Double] {
    var vector = [Double](repeating: 0.0, count: length)
    for i in vector.indices where i == value {
      vector[i] = 1.0
    }
    return vector
  }

}
