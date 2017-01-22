import RealmSwift
import RxSwift
import RxRealm

class SyncPoints {
  
  let disposeBag = DisposeBag()
  
  init(realm: Realm) {
    let points = realm.objects(RealmPoint.self)
    Observable.collection(from: points)
      .map { points in
        return "Got \(points.count) points"
      }
      .subscribe(onNext: { message in
        print(message)
      })
      .addDisposableTo(disposeBag)
  }
}
