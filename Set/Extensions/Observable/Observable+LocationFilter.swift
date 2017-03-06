import Foundation
import RxSwift
import CoreLocation

extension ObservableType where Self.E == SetPoint {
  
  private var MIN_NON_STATIONARY_DIST: Double { return 50.0 }
  
  func filterForPlaceness() -> Observable<CLLocation> {
    let lastStationaryLocation = self
      .filter { $0.activityType == .stationary }
      .map { $0.location }
    
    return Observable.combineLatest(self, lastStationaryLocation) { $0 }
      .filter { newData, lastStationaryLocation in
        switch newData.activityType {
        case .unknown, .automotive, .cycling:
          return false
        case .walking, .running:
          return newData.location.distance(from: lastStationaryLocation) < self.MIN_NON_STATIONARY_DIST
        case .stationary:
          return true
        }
      }
      .map { $0.0.location }
  }
}
