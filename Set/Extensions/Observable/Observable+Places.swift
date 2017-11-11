//import Foundation
//import CoreLocation
//
//extension ObservableType where Self.E == GPSPoint {
//  func updateSketch(places placesSketch: Clusters) -> Observable<SketchUpdate<Cluster>> {
//    return self
//      .map { point in
//        return ClustersInput(
//          x: point.location.coordinate.longitude,
//          y: point.location.coordinate.latitude,
//          date: point.location.timestamp,
//          errorCovariance: 15.0
//        )
//      }
//      .flatMap { placesInput in
//        return placesSketch.add(placesInput)
//      }
//  }
//}

//extension ObservableType where Self.E == GPSVisitEvent {
//  func updateSketch(places placesSketch: Clusters) -> Observable<SketchUpdate<Cluster>> {
//    return self
//      .map { event in
//        var mass: Double = 1
//        // If we have a departure with a valid arrival time, adjust the input mass to reflect
//        // the time spent at the place, adding one unit of mass per 2.5 minutes of time spent
//        if case .depart(let a, let departureTime) = event.action, let arrivalTime = a, departureTime > arrivalTime {
//          mass = departureTime.timeIntervalSince(arrivalTime) / (60 * 2.5)
//        }
//        return ClustersInput(
//          x: event.coordinate.longitude,
//          y: event.coordinate.latitude,
//          date: event.action.primaryTimestamp,
//          mass: mass
//        )
//      }
//      .flatMap { clustersInput in
//        return placesSketch.add(clustersInput)
//    }
//  }
//}
