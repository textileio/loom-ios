//import Foundation
//import Analytics
//
//internal extension SetSDK {
//
//  static func trackWithSegment(event: String, data: [String: Any] = [:], date: Date = now) {
//    var properties = data
//    properties["timestamp"] = date
//    if SetSDK.instance.running {
//      properties["running"] = true
//      SEGAnalytics.shared().identify(SetSDK.instance.configuration.userId)
//      SEGAnalytics.shared().track(event + " : " + SetSDK.instance.configuration.userId,
//                                  properties: properties)
//    } else {
//      properties["running"] = false
//      SEGAnalytics.shared().track(event + " : NO USER", properties: properties)
//    }
//  }
//
//}
