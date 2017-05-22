import RxSwift
import RealmSwift

struct RealmChangeset {
  let deletions: [Int]
  let insertions: [Int]
  let modifications: [Int]
}

extension ObservableType where E: RealmCollection {

  static func of(collection: E) -> Observable<E> {
    return Observable.create { observer -> Disposable in
      let token = collection.addNotificationBlock { collectionChange in
        let value: E
        switch collectionChange {
        case .initial(let initial):
          value = initial
        case .update(let new, _, _, _):
          value = new
        case .error(let error):
          observer.onError(error)
          return
        }
        observer.onNext(value)
      }
      return Disposables.create {
        token.stop()
      }
    }
  }

  static func changeset(ofCollection collection: E) -> Observable<(E, RealmChangeset?)> {
    return Observable.create { observer -> Disposable in
      let token = collection.addNotificationBlock { collectionChange in
        switch collectionChange {
        case .initial(let initial):
          observer.onNext((initial, nil))
        case .update(let new, let deletions, let insertions, let modifications):
          observer.onNext((new, RealmChangeset(deletions: deletions, insertions: insertions, modifications: modifications)))
        case .error(let error):
          observer.onError(error)
          return
        }
      }
      return Disposables.create {
        token.stop()
      }
    }
  }
}
