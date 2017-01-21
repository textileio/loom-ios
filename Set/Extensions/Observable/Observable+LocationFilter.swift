import Foundation
import RxSwift
import CoreLocation

extension ObservableType where Self.E == (CLLocation, SetActivityType) {
  
  private var MIN_NON_STATIONARY_DIST: Double { return 50.0 }
  
  func filterForPlaceness() -> Observable<CLLocation> {
    let lastStationaryLocation = self
      .filter { $1 == .stationary }
      .map { $0.0 }
    
    return Observable.combineLatest(self, lastStationaryLocation) { $0 }
      .filter { newData, lastStationaryLocation in
        switch newData.1 {
        case .unknown, .automotive:
          return false
        case .walking, .running:
          return newData.0.distance(from: lastStationaryLocation) < self.MIN_NON_STATIONARY_DIST
        case .stationary:
          return true
        }
      }
      .map { $0.0.0 }
  }
}
