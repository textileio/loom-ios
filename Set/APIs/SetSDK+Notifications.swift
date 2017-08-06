import Foundation
import UIKit
import UserNotifications

public extension SetSDK {

  public func registeredForPushNotifications(withToken token: Data) {
    let tokenParts = token.map { data -> String in
      return String(format: "%02.2hhx", data)
    }
    let token = tokenParts.joined()
    print("Device Token: \(token)")
  }

  public func failedToRegisteredForPushNotifications(withError error: Error) {
    print("Failed to register: \(error)")
  }

  public func didReceiveRemoteNotification(userInfo: [AnyHashable : Any], fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
    guard let aps = userInfo["aps"] as? [String: AnyObject], aps["content-available"] as? Int == 1 else {
      completionHandler(.noData)
      return
    }
    pushReceived.onNext(())
    completionHandler(.newData)
  }

}
