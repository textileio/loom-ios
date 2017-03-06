import Foundation
import CoreLocation
import CoreMotion
import RxSwift
import Sketches
import UserNotifications

class SetLocationService: NSObject, LocationService, CLLocationManagerDelegate {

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

  private var lastGoodLocations: Variable<[CLLocation]> = Variable.init([])
  lazy private(set) var locationData: Observable<SetPoint> = self.lastGoodLocations.asObservable()
    .flatMap {
      return $0.last.map(Observable.just) ?? Observable.empty()
    }
    .map { [weak self] location in
      return SetPoint(location: location, activityType: self?.currentActivityType ?? .unknown)
    }
    .shareReplay(0)

  private let MaxBGTime: TimeInterval = 170
  private let MinBGTime: TimeInterval = 2
  private let WaitForLocationsTime: TimeInterval = 3
  private let AcceptableLocationAccuracy: CLLocationAccuracy = 10

  private let locationManager = CLLocationManager()
  private let significantLocationManager = CLLocationManager()
  private let activities = CMMotionActivityManager().rx_activity
  private var currentActivityType = SetActivityType.unknown
  private let disposeBag = DisposeBag()

  private var isRunning = false
  private var isManagerRunning = false
  private var checkLocationTimer: Timer?
  private var waitTimer: Timer?
  private var task: UIBackgroundTaskIdentifier = UIBackgroundTaskInvalid
  private var lastLocations = [CLLocation]()

  override init() {
    super.init()
    locationManager.desiredAccuracy = kCLLocationAccuracyBest
    locationManager.distanceFilter = kCLDistanceFilterNone
    locationManager.allowsBackgroundLocationUpdates = true
    locationManager.pausesLocationUpdatesAutomatically = false
    locationManager.delegate = self

    significantLocationManager.desiredAccuracy = kCLLocationAccuracyThreeKilometers
    significantLocationManager.allowsBackgroundLocationUpdates = true
    significantLocationManager.pausesLocationUpdatesAutomatically = false
    significantLocationManager.delegate = self

    currentActivityType = .unknown

    bindStoredState()
  }

  func start() {
    locationManager.requestAlwaysAuthorization()
    startUpdatingLocation()
    significantLocationManager.startMonitoringSignificantLocationChanges()
  }

  func stop() {
    stopUpdatingLocation(true)
    significantLocationManager.stopMonitoringSignificantLocationChanges()
  }

  private func getNextCheckLocationInterval() -> TimeInterval {
    switch currentActivityType {
    case .unknown, .stationary:
      return MaxBGTime
    case .walking, .running, .automotive, .cycling:
      return 60
    }
  }

  private func bindStoredState() {
    activities
      .subscribe(onNext: { [weak self] activity in
        var type: SetActivityType?
        if activity.stationary {
          type = .stationary
        } else if activity.walking {
          type = .walking
        } else if activity.running {
          type = .running
        } else if activity.cycling {
          type = .running
        } else if activity.automotive {
          type = .automotive
        } else if activity.unknown {
          type = self?.currentActivityType // use last known value
        }
        if let type = type, type != self?.currentActivityType {
          self?.currentActivityType = type
        }
      })
      .addDisposableTo(disposeBag)
  }

  private func startUpdatingLocation() {
    if isRunning {
      stopUpdatingLocation()
    }
    isRunning = true
    addNotifications()
    startLocationManager()
  }

  private func stopUpdatingLocation(_ includeNotifications: Bool = false) {
    isRunning = false

    stopLocationManager()
    stopBackgroundTask()
    stopCheckLocationTimer()
    if includeNotifications {
      removeNotifications()
    }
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

  @objc func applicationDidEnterBackground() {
    stopBackgroundTask()
    startBackgroundTask()
  }

  @objc func applicationDidBecomeActive() {
    stopBackgroundTask()
  }

  public func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
    if !isRunning && manager.distanceFilter == kCLLocationAccuracyThreeKilometers {
      startUpdatingLocation() // hack to restart
      return
    }
    guard isManagerRunning else { return }
    guard locations.count > 0 else { return }

    lastLocations = locations

    if waitTimer == nil {
      startWaitTimer()
    }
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

  @objc func checkLocationTimerEvent() {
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
