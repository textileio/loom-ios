import SystemConfiguration
import RxSwift

internal enum ReachabilityStatus {
  case reachable(viaWiFi: Bool)
  case unreachable
}

extension ReachabilityStatus {

  var reachable: Bool {
    switch self {
    case .reachable:
      return true
    case .unreachable:
      return false
    }
  }

  var reachableViaWiFi: Bool {
    switch self {
    case .reachable(let viaWiFi):
      return viaWiFi
    case .unreachable:
      return false
    }
  }

}

// Reference: https://stackoverflow.com/questions/39558868/check-internet-connection-ios-10#answer-40574012
internal final class Reachability: Updatable {

  lazy private(set) var status: Observable<ReachabilityStatus> = self.latestStatus
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
    .share()
  let latestStatus: Variable<ReachabilityStatus?> = Variable(nil)

  func update() {

    var zeroAddress = sockaddr_in()
    zeroAddress.sin_len = UInt8(MemoryLayout<sockaddr_in>.size)
    zeroAddress.sin_family = sa_family_t(AF_INET)

    guard let defaultRouteReachability = withUnsafePointer(to: &zeroAddress, {
      $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
        SCNetworkReachabilityCreateWithAddress(nil, $0)
      }
    }) else {
      latestStatus.value = .unreachable
      return
    }

    var flags: SCNetworkReachabilityFlags = []
    guard SCNetworkReachabilityGetFlags(defaultRouteReachability, &flags) else {
      latestStatus.value = .unreachable
      return
    }

    if flags.contains(.reachable) == false {
      // The target host is not reachable.
      latestStatus.value = .unreachable
    }
    else if flags.contains(.isWWAN) == true {
      // WWAN connections are OK if the calling application is using the CFNetwork APIs.
      latestStatus.value = .reachable(viaWiFi: false)
    }
    else if flags.contains(.connectionRequired) == false {
      // If the target host is reachable and no connection is required then we'll assume that you're on Wi-Fi...
      latestStatus.value = .reachable(viaWiFi: true)
    }
    else if (flags.contains(.connectionOnDemand) == true || flags.contains(.connectionOnTraffic) == true) && flags.contains(.interventionRequired) == false {
      // The connection is on-demand (or on-traffic) if the calling application is using the CFSocketStream or higher APIs and no [user] intervention is needed
      latestStatus.value = .reachable(viaWiFi: true)
    }
    else {
      latestStatus.value = .unreachable
    }
  }

}
