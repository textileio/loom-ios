import Foundation

internal protocol CurrentCycleProvider {
  var cycle: CurrentCycle { get }
  var start: Date { get }
}

internal struct CurrentCycle {
  let places: [Place]
  let offsets: [Double]
  let likelihood: Double
}
