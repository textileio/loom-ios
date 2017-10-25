import UIKit

internal final class ApplicationStateProvider: Provider {
  typealias T = ApplicationState

  func getLatest(completion: (ApplicationState?) -> Void) {
    completion(ApplicationState(UIApplication.shared.applicationState, timestamp: now))
  }
}
