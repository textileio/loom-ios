//import Foundation
//import CoreLocation
//
//extension ObservableType where Self.E == GPSVisitEvent {
//
//  func toPoints() -> Observable<GPSPoint> {
//    return self
//      .map { event -> GPSPoint in
//        switch event.action {
//        case .arrive(let time):
//          let location = CLLocation(coordinate: event.coordinate,
//                                    altitude: 0,
//                                    horizontalAccuracy: event.horizontalAccuracy,
//                                    verticalAccuracy: 0,
//                                    timestamp: time)
//          return GPSPoint(type: .arrival, location: location)
//        case .depart(let arrivalTime, let departureTime):
//          let location = CLLocation(coordinate: event.coordinate,
//                                    altitude: 0,
//                                    horizontalAccuracy: event.horizontalAccuracy,
//                                    verticalAccuracy: 0,
//                                    timestamp: departureTime)
//          return GPSPoint(type: .departure, location: location, secondaryTimestamp: arrivalTime)
//        }
//      }
//  }
//
//}
