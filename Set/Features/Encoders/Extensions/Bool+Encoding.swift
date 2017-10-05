import Foundation

extension Bool {

  func encode() -> [Double] {
    return [self ? 1.0 : 0]
  }

}
