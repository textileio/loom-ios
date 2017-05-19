import Foundation
import CoreLocation
import CoreMotion
import RxSwift

class SetLocationService: NSObject, LocationService {

  lazy private(set) var locationData: Observable<SetPoint> = self.locationManager.rx.didUpdateLocations
    .map { $0.last }
    .filter { $0 != nil }
    .map { location in
      let location = location!
      return SetPoint(location: location, activityType: self.currentActivityType)
    }
    .share()

  private let locationManager = CLLocationManager()
  private let significantLocationManager = CLLocationManager()
  private let activities = CMMotionActivityManager().rx_activity

  private let disposeBag = DisposeBag()

  private var currentActivityType = SetActivityType.stationary

  private var isRunning = false

  private var appDelegate: AppDelegate = UIApplication.shared.delegate as! AppDelegate

  override init() {
    super.init()
    locationManager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    locationManager.distanceFilter = kCLDistanceFilterNone
    locationManager.allowsBackgroundLocationUpdates = true
    locationManager.pausesLocationUpdatesAutomatically = false
    significantLocationManager.allowsBackgroundLocationUpdates = true
    significantLocationManager.pausesLocationUpdatesAutomatically = false

    locationManager.rx.didPauseLocationUpdates
      .subscribe(onNext: { [weak self] _ in
        self?.startLocationManager()
      })
      .disposed(by: disposeBag)

    significantLocationManager.rx.didUpdateLocations
      .subscribe(onNext: { [weak self] _ in
        self?.appDelegate.scheduleLocalNotification(withBody: "received sig change location")
        guard
          let `self` = self,
          !self.isRunning else { return }
        self.startUpdatingLocation() // hack to restart task cycle from a sig. change update
      })
      .addDisposableTo(disposeBag)

    activities
      .subscribe(onNext: { [weak self] activity in
        guard
          let `self` = self,
          activity.confidence == .high else { return }
        var type: SetActivityType?
        if activity.walking {
          type = .walking
        } else if activity.running {
          type = .running
        } else if activity.cycling {
          type = .cycling
        } else if activity.automotive {
          type = .automotive // Should be before stationary since both may be true, i.e., let's not get stop lights
        } else if activity.stationary {
          type = .stationary
        }
        if let type = type, type != self.currentActivityType {
          self.currentActivityType = type
        }
      })
      .addDisposableTo(disposeBag)
  }

  func start() {
    locationManager.requestAlwaysAuthorization()
    startUpdatingLocation()
    significantLocationManager.startMonitoringSignificantLocationChanges()
  }

  func stop() {
    stopUpdatingLocation()
    significantLocationManager.stopMonitoringSignificantLocationChanges()
  }

  private func startUpdatingLocation() {
    appDelegate.scheduleLocalNotification(withBody: "startUpdatingLocation")
    if isRunning {
      stopUpdatingLocation()
    }
    isRunning = true
    addNotifications()
    startLocationManager()
  }

  private func stopUpdatingLocation() {
    isRunning = false
    stopLocationManager()
    removeNotifications()
  }

  private func addNotifications() {
    removeNotifications()
    NotificationCenter.default.addObserver(self, selector:  #selector(applicationDidEnterBackground),
                                           name: NSNotification.Name.UIApplicationDidEnterBackground,
                                           object: nil)
    NotificationCenter.default.addObserver(self, selector:  #selector(applicationDidBecomeActive),
                                           name: NSNotification.Name.UIApplicationDidBecomeActive,
                                           object: nil)
  }

  private func removeNotifications() {
    NotificationCenter.default.removeObserver(self) // swiftlint:disable:this notification_center_detachment
  }

  private func startLocationManager() {
    locationManager.startUpdatingLocation()
  }

  private func stopLocationManager() {
    locationManager.stopUpdatingLocation()
  }

  @objc private func applicationDidEnterBackground() {

  }

  @objc private func applicationDidBecomeActive() {
    
  }
}

