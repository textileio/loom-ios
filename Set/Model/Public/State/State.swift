public protocol State {
  var name: String { get }
  var bounds: Bounds { get }
  var confidence: Double { get }
}
