import Foundation
import RxSwift

extension SetSDK {

  internal func getPoints() -> Observable<([Point], RealmChangeset?)> {
    return realm.asObservable()
      .filter { $0 != nil }
      .map { $0! }
      .flatMap { realm in
        Observable.changeset(ofCollection: realm.objects(RealmPoint.self))
      }
      .map { (points, changeset) in
        return (points.map { Point(persisted: $0) }, changeset)
      }
  }

}
