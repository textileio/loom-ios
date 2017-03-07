import Foundation
import CoreLocation
import CoreMotion
import RxSwift
import Sketches
import UserNotifications

class SetLocationService: NSObject, LocationService {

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

  private var lastLocations = [CLLocation]()
  private var lastGoodLocations: Variable<[CLLocation]> = Variable([])
  lazy private(set) var locationData: Observable<SetPoint> = self.lastGoodLocations.asObservable()
    .flatMap {
      return $0.last.map(Observable.just) ?? Observable.empty()
    }
    .map { [weak self] location in
      return SetPoint(location: location, activityType: self?.currentActivityType ?? .stationary)
    }
    .shareReplay(0)

  private let MaxBGTime: TimeInterval = 170
  private let ActiveBGTime: TimeInterval = 60
  private let WaitForLocationsTime: TimeInterval = 3
  private let AcceptableLocationAccuracy: CLLocationAccuracy = 100
  private let KeepActivityHistoryCount: Int = 10

  private let locationManager = CLLocationManager()
  private let significantLocationManager = CLLocationManager()
  private let activities = CMMotionActivityManager().rx_activity
  private let disposeBag = DisposeBag()

  private var isRunning = false
  private var isManagerRunning = false
  private var checkLocationTimer: Timer?
  private var waitTimer: Timer?
  private var task: UIBackgroundTaskIdentifier = UIBackgroundTaskInvalid
  private var currentActivityType = SetActivityType.stationary

  override init() {
    super.init()
    locationManager.desiredAccuracy = kCLLocationAccuracyBest
    locationManager.distanceFilter = kCLDistanceFilterNone
    locationManager.allowsBackgroundLocationUpdates = true
    locationManager.pausesLocationUpdatesAutomatically = false
    significantLocationManager.allowsBackgroundLocationUpdates = true
    significantLocationManager.pausesLocationUpdatesAutomatically = false

    locationManager.rx.didUpdateLocations
      .subscribe(onNext: { [weak self] locations in
        guard
          let `self` = self,
          self.isManagerRunning,
          locations.count > 0 else { return }
        self.lastLocations = locations
        if self.waitTimer == nil {
          self.startWaitTimer()
        }
      })
      .addDisposableTo(disposeBag)

    significantLocationManager.rx.didUpdateLocations
      .subscribe(onNext: { [weak self] location in
        guard
          let `self` = self,
          !self.isRunning else { return }
        self.notify("Rebooted location")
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
          type = .automotive
        } else if activity.stationary {
          type = .stationary // Should be after auto since both may be true, i.e., at a stop light
        }
        if let type = type, type != self.currentActivityType {
          let lastActivityType = self.currentActivityType
          self.currentActivityType = type
          if lastActivityType == .stationary {
            self.resetUpdatingLocation()
          }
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
    stopBackgroundTask()
    stopCheckLocationTimer()
    removeNotifications()
  }

  private func resetUpdatingLocation() {
    isRunning = false
    stopWaitTimer()
    stopLocationManager()
    stopBackgroundTask()
    stopCheckLocationTimer()
    isRunning = true
    startLocationManager()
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
    NotificationCenter.default.removeObserver(self)
  }

  private func startLocationManager() {
    isManagerRunning = true
    locationManager.startUpdatingLocation()
  }

  private func stopLocationManager() {
    isManagerRunning = false
    locationManager.stopUpdatingLocation()
  }

  @objc private func applicationDidEnterBackground() {
    stopBackgroundTask()
    startBackgroundTask()
  }

  @objc private func applicationDidBecomeActive() {
    stopBackgroundTask()
  }

  private func startCheckLocationTimer() {
    stopCheckLocationTimer()
    checkLocationTimer = Timer.scheduledTimer(timeInterval: getNextCheckLocationInterval(),
                                              target: self,
                                              selector: #selector(checkLocationTimerEvent),
                                              userInfo: nil,
                                              repeats: false)
  }

  private func stopCheckLocationTimer() {
    if let timer = checkLocationTimer {
      timer.invalidate()
      checkLocationTimer = nil
    }
  }

  private func getNextCheckLocationInterval() -> TimeInterval {
    switch currentActivityType {
    case .stationary:
      return MaxBGTime
    case .walking, .running, .automotive, .cycling:
      return ActiveBGTime
    }
  }

  @objc private func checkLocationTimerEvent() {
    stopCheckLocationTimer()
    startLocationManager()
    // starting from iOS 7 and above stop background task with delay, otherwise location service won't start
    self.perform(#selector(stopAndResetBgTaskIfNeeded), with: nil, afterDelay: 1)
  }

  private func startWaitTimer() {
    stopWaitTimer()
    waitTimer = Timer.scheduledTimer(timeInterval: WaitForLocationsTime,
                                     target: self,
                                     selector: #selector(waitTimerEvent),
                                     userInfo: nil,
                                     repeats: false)
  }

  private func stopWaitTimer() {
    if let timer = waitTimer {
      timer.invalidate()
      waitTimer = nil
    }
  }

  @objc private func waitTimerEvent() {
    stopWaitTimer()
    if acceptableLocationAccuracyRetrieved() {
      startBackgroundTask()
      startCheckLocationTimer()
      stopLocationManager()
      lastGoodLocations.value = lastLocations
    } else {
      startWaitTimer()
    }
  }

  private func acceptableLocationAccuracyRetrieved() -> Bool {
    guard let location = lastLocations.last else { return false }
    return location.verticalAccuracy >= 0 &&
      location.horizontalAccuracy <= AcceptableLocationAccuracy
  }

  @objc private func stopAndResetBgTaskIfNeeded()  {
    if isManagerRunning {
      stopBackgroundTask()
    } else {
      stopBackgroundTask()
      startBackgroundTask()
    }
  }

  private func startBackgroundTask() {
    let state = UIApplication.shared.applicationState
    if ((state == .background || state == .inactive) && task == UIBackgroundTaskInvalid) {
      task = UIApplication.shared.beginBackgroundTask(expirationHandler: {
        self.checkLocationTimerEvent()
      })
    }
  }

  @objc private func stopBackgroundTask() {
    guard task != UIBackgroundTaskInvalid else { return }
    UIApplication.shared.endBackgroundTask(task)
    task = UIBackgroundTaskInvalid
  }

  private func notify(_ message: String) {
    let content = UNMutableNotificationContent()
    content.body = message
    UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: UUID().uuidString,
                                                                 content: content,
                                                                 trigger: nil))
  }

}
