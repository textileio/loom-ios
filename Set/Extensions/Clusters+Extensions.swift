import Foundation

internal extension Clusters {

  func add(event: GPSVisitEvent) -> SketchUpdate<Cluster> {
    var mass: Double = 1
    // If we have a departure with a valid arrival time, adjust the input mass to reflect
    // the time spent at the place, adding one unit of mass per 2.5 minutes of time spent
    if case .depart(let a, let departureTime) = event.action,
       let arrivalTime = a, departureTime > arrivalTime {
      mass = departureTime.timeIntervalSince(arrivalTime) / (60 * 2.5)
    }
    return add(ClustersInput(x: event.coordinate.longitude,
                             y: event.coordinate.latitude,
                             date: event.action.primaryTimestamp,
                             mass: mass))
  }
}