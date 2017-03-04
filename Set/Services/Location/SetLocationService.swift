import Foundation
import CoreLocation
import CoreMotion
import RxSwift
import Sketches
import UserNotifications

class SetLocationService: LocationService {

  lazy private(set) var authorized: Observable<Bool> = Observable.deferred { _ -> Observable<CLAuthorizationStatus> in
    let status = CLLocationManager.authorizationStatus()
    return self.locationManager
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

  lazy private(set) var locationData: Observable<SetPoint> = self.locationManager.rx.didUpdateLocations
    .flatMap {
      return $0.last.map(Observable.just) ?? Observable.empty()
    }
    .filter { [weak self] location in
      guard let _self = self else { return false }
      return _self.locationIsValid(location)
    }
    .map { [weak self] location in
      self?.notify("got set point")
      return SetPoint(location: location, activityType: self?.currentActivityType ?? .unknown)
    }
    .shareReplay(0)

  private let locationManager = CLLocationManager()
  private let activities = CMMotionActivityManager().rx_activity
  private let disposeBag = DisposeBag()

  private var nextLocationTimestampMin = Date()
  private var currentActivityType = SetActivityType.unknown
  private var currentRegion: CLRegion?

  init() {
    locationManager.desiredAccuracy = kCLLocationAccuracyBest
    locationManager.distanceFilter = kCLDistanceFilterNone
    locationManager.allowsBackgroundLocationUpdates = true
    locationManager.pausesLocationUpdatesAutomatically = false

    bindStoredState()
    locationData
      .subscribe(onNext: { [weak self] point in
        self?.updateStoredState(withLocation: point.location)
      })
      .addDisposableTo(disposeBag)

    locationManager.rx.didStartMonitoringForRegion
      .subscribe(onNext: { [weak self] region in
        self?.notify("started region" + region.identifier)
        self?.stop()
      })
      .addDisposableTo(disposeBag)

    locationManager.rx.didExitRegion
      .subscribe(onNext: { [weak self] region in
        self?.notify("exited region " + region.identifier)
        self?.locationManager.stopMonitoring(for: region)
        self?.start()
      })
      .addDisposableTo(disposeBag)
  }

  func start() {
    nextLocationTimestampMin = Date()
    currentActivityType = .unknown

    if CLLocationManager.locationServicesEnabled() {
      switch(CLLocationManager.authorizationStatus()) {
      case .authorizedAlways:
        break
      default:
        locationManager.requestAlwaysAuthorization()
      }
    }

    locationManager.startUpdatingLocation()
    locationManager.startMonitoringSignificantLocationChanges()
  }

  func stop() {
    locationManager.stopUpdatingLocation()
    locationManager.stopMonitoringSignificantLocationChanges()
  }

  private func getNextLocationTimestampMin(from timestamp: Date) -> Date {
    switch currentActivityType {
    case .unknown:
      return timestamp // case should never be called (unknown is initial value only)
    case .stationary:
      return timestamp.addingTimeInterval(120)
    case .walking, .running, .automotive:
      return timestamp.addingTimeInterval(30)
    }
  }

  private func locationIsValid(_ location: CLLocation) -> Bool {
    // Ignore initial unknown activity type
    // Ignore locations from earlier than that needed by current activity
    // Ignore cell tower and wifi locations (verticalAccuracy < 0)
    // Ignore "invalid" locations (horizontalAccuracy < 0)
    return
      self.currentActivityType != .unknown &&
      location.timestamp.timeIntervalSince(self.nextLocationTimestampMin) >= 0 &&
      location.verticalAccuracy >= 0 &&
      location.horizontalAccuracy >= 0
  }

  private func updateStoredState(withLocation location: CLLocation) {
    nextLocationTimestampMin = getNextLocationTimestampMin(from: location.timestamp)

    if let currentKnownPlace = SetSDK.getCurrentKnownPlace(),
      CLLocationManager.isMonitoringAvailable(for: CLCircularRegion.self) {
      let coordinate = CLLocationCoordinate2DMake(currentKnownPlace.median[1], currentKnownPlace.median[0])
      currentRegion = CLCircularRegion(center: CLLocationCoordinate2D(latitude: coordinate.latitude,
                                                                      longitude: coordinate.longitude), radius: 50.0, identifier: currentKnownPlace.id)
      locationManager.startMonitoring(for: currentRegion!)
    }
  }

  private func bindStoredState() {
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
          self?.nextLocationTimestampMin = Date()
        }
      })
      .addDisposableTo(disposeBag)
  }

  private func notify(_ message: String) {
    let content = UNMutableNotificationContent()
    content.body = message
    UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: UUID().uuidString,
                                                                 content: content,
                                                                 trigger: nil))
  }

}
