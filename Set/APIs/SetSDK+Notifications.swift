import Foundation
import UIKit
import UserNotifications
import Analytics

public extension SetSDK {

  public static func registeredForPushNotifications(withToken token: Data) {
    let tokenParts = token.map { data -> String in
      return String(format: "%02.2hhx", data)
    }
    SetSDK.instance.registeredForPushNotifications(withToken: tokenParts.joined())
  }

  public static func failedToRegisterForPushNotifications(withError error: Error) {
    print("Failed to register: \(error)")
  }

  public static func receivedRemoteNotification(userInfo: [AnyHashable : Any], fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
    guard let aps = userInfo["aps"] as? [String: AnyObject], aps["content-available"] as? Int == 1 else {
      completionHandler(.noData)
      return
    }
    if userInfo["recipesAvailable"] as? Bool == true {
      SetSDK.trackWithSegment(event: "Silent push: recipes")
      SetSDK.instance.refreshRecipes()
    } else {
      SetSDK.trackWithSegment(event: "Silent push: keepalive")
      SetSDK.instance.pushReceived.onNext(())
    }
    SetSDK.instance.notifier.displayNotification(body: "Silent push received")

    DispatchQueue.main.asyncAfter(deadline: .now() + 10) {
      SetSDK.trackWithSegment(event: "Calling completionHandler")
      completionHandler(.newData)
    }
  }

}
