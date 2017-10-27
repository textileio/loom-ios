import Foundation

internal struct CurrentCycle {
  let places: [Place]
  let offsets: [Double]
  let likelihood: Double
  let start: Date
  let timeDelta: TimeInterval
}
