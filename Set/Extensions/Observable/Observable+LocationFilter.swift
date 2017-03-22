import Foundation
import RxSwift
import CoreLocation

extension ObservableType where Self.E == SetPoint {

  private var MinNonStationaryDistance: Double { return 50.0 }

  func filterForPlaceness() -> Observable<CLLocation> {

    let lastStationaryLocation = self
      .filter { $0.activityType == .stationary && $0.location.horizontalAccuracy < self.MinNonStationaryDistance }
      .map { $0.location }

    return Observable.combineLatest(self, lastStationaryLocation) { $0 }
      .filter { newData, lastStationaryLocation in
        switch newData.activityType {
        case .cycling, .automotive:
          return false
        case .walking, .running:
          return newData.location.distance(from: lastStationaryLocation) < self.MinNonStationaryDistance
        case .stationary:
          return true
        }
      }
      .map { $0.0.location }
  }

  func triggerForNonPlaceness() -> Observable<CLLocation> {
    /*
    // Experiment with Moving Window of locations to ensure no sudden stationary point jumps
    let lastStationaryLocation = self
      .scan(Array<SetPoint>()) { seed, newValue in
        if let lastSeed = seed.last {
          return [lastSeed, newValue]
        } else {
          return [newValue, newValue]
        }
      }
      .filter { setPoints -> Bool in
        guard let current = setPoints.last else {
          return false
        }
        return current.activityType == .stationary && current.location.horizontalAccuracy < self.MinNonStationaryDistance
      }
      .map { setPoints -> CLLocation in
        let previous = setPoints.first!
        let current = setPoints.last!
        if previous.activityType == .stationary,
           current.location.timestamp.timeIntervalSince(previous.location.timestamp) < 60.0 * 5 {
          let newLat = (current.location.coordinate.latitude + previous.location.coordinate.latitude) / 2.0
          let newLon =  (current.location.coordinate.longitude + previous.location.coordinate.longitude) / 2.0
          return CLLocation(
            coordinate:         CLLocationCoordinate2DMake(newLat, newLon),
            altitude:           current.location.altitude,
            horizontalAccuracy: current.location.horizontalAccuracy,
            verticalAccuracy:   current.location.verticalAccuracy,
            course:             current.location.course,
            speed:              current.location.speed,
            timestamp:          current.location.timestamp
          )
        }
        return current.location
      }
    */

    let lastStationaryLocation = self
      .filter { $0.activityType == .stationary && $0.location.horizontalAccuracy < self.MinNonStationaryDistance }
      .map { $0.location }

    return Observable.combineLatest(self, lastStationaryLocation) { $0 }
      .filter { newData, lastStationaryLocation in
        switch newData.activityType {
        case .cycling, .automotive:
          return true
        case .walking, .running:
          return newData.location.distance(from: lastStationaryLocation) >= self.MinNonStationaryDistance
        case .stationary:
          return false
        }
      }
      .map { $0.0.location }
  }
}
