import Foundation
import UIKit

internal final class ProductionApplicationStateProvider: ApplicationStateProvider {
  let state: Variable<ApplicationState?> = Variable(nil)
  lazy private(set) var updates: Observable<ApplicationState> = self.state
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
    .share()

  func update() {
    state.value = ApplicationState(value: UIApplication.shared.applicationState, timestamp: now)
  }
}
