import Foundation
import CoreLocation
import CoreMotion
import RxSwift
import UserNotifications

class SetLocationService: LocationService {

  lazy private(set) var locationData: Observable<SetPoint> = self.latestPoint
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
    .share()

  private let latestPoint: Variable<SetPoint?> = Variable(nil)

  private let locationManager = CLLocationManager()
  private let sustainingLocationManager = CLLocationManager()
  private let significantLocationManager = CLLocationManager()

  private let activities = CMMotionActivityManager().rx_activity
    .filter { $0.confidence == .high }
    .map { activity -> SetActivityType? in
      if activity.walking {
        return .walking
      } else if activity.running {
        return .running
      } else if activity.cycling {
        return .cycling
      } else if activity.automotive {
        return .automotive // Should be before stationary since both may be true, i.e., let's not get stop lights
      } else if activity.stationary {
        return .stationary
      } else {
        return nil
      }
    }
    .filter { $0 != nil }
    .map { $0! }
    .distinctUntilChanged()
    .replay(1)

  private var startStopDisposeBag = DisposeBag()
  private var samplingDisposeBag = DisposeBag()

  private var currentActivityType = Variable(SetActivityType.stationary)

  init() {
    locationManager.desiredAccuracy = kCLLocationAccuracyBest
    locationManager.distanceFilter = kCLDistanceFilterNone
    locationManager.allowsBackgroundLocationUpdates = true
    locationManager.pausesLocationUpdatesAutomatically = false

    sustainingLocationManager.desiredAccuracy = kCLLocationAccuracyThreeKilometers
    sustainingLocationManager.distanceFilter = kCLDistanceFilterNone
    sustainingLocationManager.allowsBackgroundLocationUpdates = true
    sustainingLocationManager.pausesLocationUpdatesAutomatically = false

    significantLocationManager.allowsBackgroundLocationUpdates = true
    significantLocationManager.pausesLocationUpdatesAutomatically = false
  }

  func resetSampling(withInterval interval: TimeInterval? = nil) {
    samplingDisposeBag = DisposeBag()

    let interval = interval ?? timeInterval(forActivityType: currentActivityType.value)

    let point = locationManager.rx.didUpdateLocations
      .map { $0.last }
      .filter { $0 != nil && $0!.horizontalAccuracy >= 0 }
      .map { $0! }
      .withLatestFrom(activities) { location, activityType -> SetPoint in
        return SetPoint(location: location, activityType: activityType)
      }
      .take(10, scheduler: MainScheduler.instance)
      .reduce(nil) { bestPoint, point -> SetPoint in
        guard let bestPoint = bestPoint else { return point }
        return point.location.horizontalAccuracy <= bestPoint.location.horizontalAccuracy ? point : bestPoint
      }
      .filter { $0 != nil }
      .map { $0! }
      .do(onNext: { [weak self] point in
        self?.latestPoint.value = point
        self?.scheduleLocalNotification(withBody: "Point with accuracy = \(point.location.horizontalAccuracy)")
      },onCompleted: { [weak self] _ in
        self?.locationManager.stopUpdatingLocation()
        self?.sustainingLocationManager.startUpdatingLocation()
      })

    let sustaining = sustainingLocationManager.rx.didUpdateLocations
      .ignoreElements()
      .map { $0.last }
      .filter { $0 != nil && $0!.horizontalAccuracy >= 0 }
      .map { $0! }
      .withLatestFrom(activities) { location, activityType -> SetPoint in
        return SetPoint(location: location, activityType: activityType)
      }
      .take(interval, scheduler: MainScheduler.instance)
      .do(onCompleted: { [weak self] _ in
        self?.sustainingLocationManager.stopUpdatingLocation()
        self?.resetSampling()
      })

    point.concat(sustaining)
      .bind { _ in }
      .disposed(by: samplingDisposeBag)

    locationManager.startUpdatingLocation()
  }

  func start() {
    locationManager.requestAlwaysAuthorization()

    // locationManager and sustainingLocationManager and started/stopped in resetSampling()
    significantLocationManager.startMonitoringSignificantLocationChanges()

    Observable.of(
      sustainingLocationManager.rx.didPauseLocationUpdates,
      locationManager.rx.didPauseLocationUpdates
    )
      .merge()
      .bind { [weak self] _ in
        self?.start()
      }
      .disposed(by: startStopDisposeBag)

    // Maybe not needed?
    significantLocationManager.rx.didUpdateLocations
      .bind { _ in }
      .addDisposableTo(startStopDisposeBag)

    activities.connect().disposed(by: startStopDisposeBag)

    activities
      .bind(to: currentActivityType)
      .disposed(by: startStopDisposeBag)

    activities
      .map { [unowned self] activityType in
        return self.timeInterval(forActivityType: activityType)
      }
      .distinctUntilChanged()
      .bind { [weak self] timeInterval in
        self?.scheduleLocalNotification(withBody: "Resetting sampling with interval = \(timeInterval)")
        self?.resetSampling(withInterval: timeInterval)
      }
      .disposed(by: startStopDisposeBag)
  }

  func stop() {
    startStopDisposeBag = DisposeBag()
    samplingDisposeBag = DisposeBag()
    locationManager.stopUpdatingLocation()
    sustainingLocationManager.stopUpdatingLocation()
    significantLocationManager.stopMonitoringSignificantLocationChanges()
  }

  private func timeInterval(forActivityType activityType: SetActivityType) -> TimeInterval {
    switch activityType {
    case .stationary, .walking:
      return 150
    case .automotive, .cycling, .running:
      return 60
    }
  }

  private func scheduleLocalNotification(withBody body: String, sound: Bool = false) {
    let content = UNMutableNotificationContent()
    content.body = body
    if sound {
      content.sound = UNNotificationSound.default()
    }
    let request = UNNotificationRequest(identifier: UUID().uuidString,
                                        content: content,
                                        trigger: nil)
    let center = UNUserNotificationCenter.current()
    center.add(request) { (error) in
      if let error = error {
        print(error.localizedDescription)
      }
    }
  }
}

