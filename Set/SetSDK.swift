import Foundation
import RxSwift
import RealmSwift
import Sketches

public class SetSDK {

  let locationService = SetLocationService()

  private let disposeBag = DisposeBag()
//  private let realm: Realm!

  fileprivate init() {

  }

  fileprivate func launch(appToken: String, userId: String) {

    SetAPIClient.instance.login(withAppToken: appToken)
      .flatMap { [unowned self] _ in
        return self.createRealm(forUserId: userId)
      }
      .subscribe { realm in
        print(realm)
      }

//    locationService.start()
//
//    let places = Places()
//    let occurrences = Occurrences()
//
//    locationService.locationData
//      .filterForPlaceness()
//      .flatMap { location in
//        return places.add(PlacesInput(x: location.coordinate.longitude,
//                                      y: location.coordinate.latitude,
//                                      date: location.timestamp))
//      }
//      .flatMap { update in
//        return occurrences.add(update)
//      }
//      .subscribe(onNext: { data in
//        print("Got some data: \(data)")
//      })
//      .addDisposableTo(disposeBag)

  }
  
  private func createRealm(forUserId userId: String) -> Observable<Realm> {
    return Observable.create { observer -> Disposable in
      var config = Realm.Configuration()
      config.fileURL = config.fileURL!.deletingLastPathComponent().appendingPathComponent("\(userId).realm")
      do {
        let realm = try Realm(configuration: config)
        observer.onNext(realm)
        observer.onCompleted()
      }
      catch {
        observer.onError(error)
      }
      return Disposables.create()
    }
  }
}

// MARK: Static

public extension SetSDK {

  fileprivate static let instance: SetSDK = SetSDK()

  public static func launch(appToken: String, userId: String, completion: (Error?) -> ()) {
    self.instance.launch(appToken: appToken, userId: userId)
  }
}
