import Foundation
import UIKit

internal struct ApplicationState {
  let id: String
  let value: UIApplicationState
  let timestamp: Date

  init(id: String = UUID().uuidString, _ value: UIApplicationState, timestamp: Date = now) {
    self.id = id
    self.value = value
    self.timestamp = timestamp
  }
}

internal protocol ApplicationStateProvider: Updatable {
  var state: Variable<ApplicationState?> { get }
  var updates: Observable<ApplicationState> { get }
}
