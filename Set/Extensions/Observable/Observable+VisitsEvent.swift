import Foundation
import RxSwift
import CoreLocation

extension ObservableType where Self.E == VisitsEvent {

  func toPoints() -> Observable<Point> {
    return self
      .map { event -> Point in
        switch event.action {
        case .arrive(let time):
          let location = CLLocation(coordinate: event.coordinate,
                                    altitude: 0,
                                    horizontalAccuracy: event.horizontalAccuracy,
                                    verticalAccuracy: 0,
                                    timestamp: time)
          return Point(type: .arrival, location: location)
        case .depart(let arrivalTime, let departureTime):
          let location = CLLocation(coordinate: event.coordinate,
                                    altitude: 0,
                                    horizontalAccuracy: event.horizontalAccuracy,
                                    verticalAccuracy: 0,
                                    timestamp: departureTime)
          return Point(type: .departure, location: location, secondaryTimestamp: arrivalTime)
        }
      }
  }

}
