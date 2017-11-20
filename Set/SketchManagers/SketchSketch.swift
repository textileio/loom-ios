import Foundation

internal protocol SketchSketch {
  /// Input type
  associatedtype T
  /// Centroid type
  associatedtype C: Sketchable
  /// Centroid type
  associatedtype CC: Sketchable
}
