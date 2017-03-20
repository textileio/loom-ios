import Foundation
import RxSwift
import CoreLocation

extension ObservableType where Self.E == SetPoint {

  private var MinNonStationaryDistance: Double { return 50.0 }

  func filterForPlaceness() -> Observable<CLLocation> {
    let lastStationaryLocation = self
      .filter { $0.activityType == .stationary }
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
    let lastStationaryLocation = self
      .filter { $0.activityType == .stationary }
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
