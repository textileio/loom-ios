import Foundation
import UserNotifications

internal final class Notifier: NSObject {

  override init() {
    super.init()
    UNUserNotificationCenter.current().delegate = self
  }

  func displayNotification(title: String? = nil, subtitle: String? = nil, body: String) {
//    let content = UNMutableNotificationContent()
//    if let title = title {
//      content.title = title
//    }
//    if let subtitle = subtitle {
//      content.subtitle = subtitle
//    }
//    content.body = body
//    let request = UNNotificationRequest(identifier: UUID().uuidString, content: content, trigger: nil)
//    UNUserNotificationCenter.current().add(request, withCompletionHandler: nil)
  }
}

extension Notifier: UNUserNotificationCenterDelegate {
  func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
    completionHandler([.sound, .alert, .badge])
  }
}
