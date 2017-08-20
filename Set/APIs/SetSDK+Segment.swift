import Foundation
import Analytics

internal extension SetSDK {

  static func trackWithSegment(event: String, data: [String: Any] = [:], date: Date = now) {
    guard SetSDK.instance.configuration.segmentWriteKey != nil else { return }
    var properties = data
    properties["timestamp"] = date
    SEGAnalytics.shared().track(event + " : " + SetSDK.instance.configuration.userId,
                                properties: properties)
  }

}
