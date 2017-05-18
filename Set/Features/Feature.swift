import Foundation

protocol Feature {

  init(_ feature: Feature?)

  func toVector() -> [Float]

}
