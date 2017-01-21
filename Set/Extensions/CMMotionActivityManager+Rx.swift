import CoreMotion

#if !RX_NO_MODULE
  import RxSwift
#endif

extension CMMotionActivityManager {
  static public func rx_manager(createActivityManager: @escaping () throws -> CMMotionActivityManager = { CMMotionActivityManager() }) -> Observable<ActivityManager> {
    return Observable.create { observer in
      do {
        let activityManager = try createActivityManager()
        observer.on(.next(ActivityManager(activityManager: activityManager)))
      }
      catch let e {
        observer.on(.error(e))
      }
      return Disposables.create()
      }.shareReplayLatestWhileConnected()
  }
}

var activityKey: UInt8  = 0

extension CMMotionActivityManager {
  public var rx_activity: Observable<CMMotionActivity> {
    return memoize(key: &activityKey) {
      Observable.create { [weak self] observer in
        guard let activityManager = self else {
          observer.on(.completed)
          return Disposables.create()
        }

        activityManager.startActivityUpdates(to: .main) { activity in
          guard let activity = activity else {
            return
          }
          observer.on(.next(activity))
        }

        return Disposables.create() {
          activityManager.stopActivityUpdates()
        }
      }
      .shareReplayLatestWhileConnected()
    }
  }
}

extension CMMotionActivityManager {
  func memoize<D>(key: UnsafeRawPointer, createLazily: () -> Observable<D>) -> Observable<D> {
    objc_sync_enter(self); defer { objc_sync_exit(self) }

    if let sequence = objc_getAssociatedObject(self, key) as? Observable<D> {
      return sequence
    }

    let sequence = createLazily()
    objc_setAssociatedObject(self, key, sequence, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)

    return sequence
  }
}

public struct ActivityManager {
  public let activity: Observable<CMMotionActivity>?

  public init(activityManager: CMMotionActivityManager) {
    if CMMotionActivityManager.isActivityAvailable() {
      self.activity = activityManager.rx_activity
    }
    else {
      self.activity = nil
    }
  }
}
