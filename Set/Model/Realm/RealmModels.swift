import Foundation
import RealmSwift
import Realm

let baseRealmConfig = Realm.Configuration(
  deleteRealmIfMigrationNeeded: true,
  objectTypes: [
    StreamData.self
  ]
)
