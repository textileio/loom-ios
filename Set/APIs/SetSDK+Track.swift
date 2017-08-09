import Foundation
import UIKit
import UserNotifications


public extension SetSDK {

  public static func track(event: String, date: Date = Date()) {
    SetSDK.instance.customEventsSketch.add(event: event, date: date)
  }
  
}
