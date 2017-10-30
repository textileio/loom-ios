import Foundation

internal protocol CurrentCyclesProvider {
  var homeCycle: CurrentCycle? { get }
  var workCycle: CurrentCycle? { get }
}

internal struct CurrentCycle {
  let places: [Place]
  let offsets: [Double]
  let likelihood: Double
  let from: Date
}
