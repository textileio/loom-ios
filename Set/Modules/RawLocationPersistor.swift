import RxSwift
import CoreLocation
import RealmSwift
import RxRealm

class RawLocationPersistor {
  
  let rawLocationData: Observable<(CLLocation, SetActivityType)>
  let realm: Realm
  let disposeBag = DisposeBag()
  
  func setup() {
    rawLocationData
      .map { location, activityType -> RealmPoint in
        let point = RealmPoint()
        point.accuracy = location.horizontalAccuracy
        point.datetime = location.timestamp
        point.latitude = location.coordinate.latitude
        point.longitude = location.coordinate.longitude
        point.motionType = activityType.rawValue
        point.speed = location.speed
        point.timestamp = location.timestamp.iso8601
        return point
      }
      .subscribe(realm.rx.add())
      .addDisposableTo(disposeBag)
  }
  
  
  init(rawLocationData: Observable<(CLLocation, SetActivityType)>, realm: Realm) {
    self.rawLocationData = rawLocationData
    self.realm = realm
    setup()
  }
}
