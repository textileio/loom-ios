import Foundation
import CoreLocation
import RxSwift

class GeolocationService {
  
  static let instance = GeolocationService()
  private (set) var authorized: Observable<Bool>
  private (set) var location: Observable<CLLocationCoordinate2D>
  
  private let locationManager = CLLocationManager()
  
  private init() {
    
    locationManager.distanceFilter = kCLDistanceFilterNone
    locationManager.desiredAccuracy = kCLLocationAccuracyBest
    
    authorized = Observable.deferred { [weak locationManager] _ -> Observable<CLAuthorizationStatus> in
      let status = CLLocationManager.authorizationStatus()
      guard let locationManager = locationManager else {
        return Observable.just(status)
      }
      return locationManager
        .rx.didChangeAuthorizationStatus
        .startWith(status)
      }
      .map {
        switch $0 {
        case .authorizedAlways:
          return true
        default:
          return false
        }
      }
    
    location = locationManager.rx.didUpdateLocations
      .flatMap {
        return $0.last.map(Observable.just) ?? Observable.empty()
      }
      .map { $0.coordinate }
    
    
    locationManager.requestAlwaysAuthorization()
    locationManager.startUpdatingLocation()
  }
  
}
