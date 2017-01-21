import Foundation
import CoreLocation
import CoreMotion
import RxSwift

public enum SetActivityType: Int {
  case unknown = -1
  case stationary = 0
  case walking = 1
  case running = 2
  case automotive = 3
}

public class SetLocationService {

  public let authorized: Observable<Bool>
  public private(set) var locationData: Observable<(CLLocation, SetActivityType)>!

  private let locationManager = CLLocationManager()
  private let activities = CMMotionActivityManager().rx_activity
  private let disposeBag = DisposeBag()

  private var deferringLocations =  false
  private var nextLocationTimestampMin = Date()
  private var currentActivityType = SetActivityType.unknown

  public init() {
    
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
    
    locationData = locationManager.rx.didUpdateLocations
      .flatMap {
        return $0.last.map(Observable.just) ?? Observable.empty()
      }
      .filter { [weak self] location in
        guard let _self = self else { return false }
        return _self.locationIsValid(location)
      }
      .map { [weak self] location in
        return (location, self?.currentActivityType ?? .unknown)
      }
      .do(onNext: { [weak self] data in
        self?.updateStoredState(withLocation: data.0)
      })
    
    self.locationManager.desiredAccuracy = kCLLocationAccuracyBest
    self.locationManager.distanceFilter = kCLDistanceFilterNone
    
    bindStoredState()
  }

  public func start() {
    locationManager.allowsBackgroundLocationUpdates = true
    locationManager.pausesLocationUpdatesAutomatically = false
    locationManager.requestAlwaysAuthorization()

    nextLocationTimestampMin = Date()
    deferringLocations = false
    currentActivityType = .unknown

    locationManager.startUpdatingLocation()
    locationManager.startMonitoringSignificantLocationChanges()
  }

  public func stop() {
    locationManager.stopUpdatingLocation()
    locationManager.stopMonitoringSignificantLocationChanges()
  }

  private func getNextLocationTimestampMin(from timestamp: Date) -> Date {
    switch currentActivityType {
    case .unknown:
      return timestamp // case should never be called (unknown is initial value only)
    case .stationary:
      return timestamp.addingTimeInterval(60)
    case .walking, .running, .automotive:
      return timestamp.addingTimeInterval(10)
    }
  }

  private func locationIsValid(_ location: CLLocation) -> Bool {
    // Ignore initial unknown activity type
    // Ignore locations from earlier than that needed by current activity
    // Ignore cell tower and wifi locations (verticalAccuracy < 0)
    // Ignore "invalid" locations (horizontalAccuracy < 0)
    return self.currentActivityType != .unknown &&
      location.timestamp.timeIntervalSince(self.nextLocationTimestampMin) >= 0 &&
      location.verticalAccuracy >= 0 &&
      location.horizontalAccuracy >= 0
  }
  
  private func updateStoredState(withLocation location: CLLocation) {
    nextLocationTimestampMin = getNextLocationTimestampMin(from: location.timestamp)
    
    // Try to defer updates if activity type is known
    if !deferringLocations {
      switch currentActivityType {
      case .stationary:
        locationManager.allowDeferredLocationUpdates(untilTraveled: 5, timeout: 60)
      case .walking, .running:
        locationManager.allowDeferredLocationUpdates(untilTraveled: 5, timeout: 10)
      case .automotive:
        locationManager.allowDeferredLocationUpdates(untilTraveled: 50, timeout: 10)
      default:
        break
      }
      deferringLocations = true
    }
  }
  
  private func bindStoredState() {
    locationManager.rx.didFinishDeferredUpdatesWithError
      .subscribe { [weak self] event in
        self?.deferringLocations = false
        if let element = event.element, element == nil {
          // Broken in iOS 10 (error will always be present).
          // http://stackoverflow.com/questions/39498899/deferredlocationupdatesavailable-returns-no-in-ios-10
        }
      }
      .addDisposableTo(disposeBag)
    
    activities
      .subscribe(onNext: { [weak self] activity in
        var type: SetActivityType?
        if activity.walking {
          type = .walking
        } else if activity.running {
          type = .running
        } else if activity.automotive {
          type = .automotive
        } else if activity.unknown {
          type = self?.currentActivityType // use last known value
        } else {
          type = .stationary
        }
        if let type = type, type != self?.currentActivityType {
          self?.currentActivityType = type
          
          // Activity changed. Reset next valid interval and deferred updates.
          self?.nextLocationTimestampMin = Date()
          self?.locationManager.disallowDeferredLocationUpdates()
          self?.deferringLocations = false
        }
      })
      .addDisposableTo(disposeBag)
  }

}
