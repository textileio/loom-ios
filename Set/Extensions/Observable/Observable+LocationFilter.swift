import Foundation
import RxSwift
import CoreLocation

extension ObservableType where Self.E == SetPoint {
  func filterForPlaceness() -> Observable<CLLocation> {
    return self
      .filter { point in
        switch point.activityType {
        case .automotive, .cycling:
          return false
        case .stationary, .walking, .running:
          return true
        }
      }
      .map { $0.location }
      .shareReplay(0)
  }
}
