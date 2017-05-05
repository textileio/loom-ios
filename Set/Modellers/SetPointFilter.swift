import Foundation
import RxSwift
import CoreLocation

extension ObservableType where Self.E == SetPoint {

  private var seed: SetPoint {
    return SetPoint(location: CLLocation(latitude: 0, longitude: 0), activityType: .stationary)
  }

  /// Simple Kalman Filter for SetPoints
  func kalmanFilter() -> Observable<SetPoint> {

    let previous = self.scan(seed) { last, _ in return last }

    return Observable.combineLatest(previous, self) { $0 }
      .filter { last, next in

        // Measurement noise
        let accuracy = next.location.horizontalAccuracy

        // Ignore invalid measurements
        guard accuracy > 0 && next.location.verticalAccuracy > 0 else { return false }

        // First point initializes filter
        // When activity changes, re-initialize filter, just returning the measurement as output
        guard let lastCovariance = last.covariance, next.activityType == last.activityType else {
          next.covariance = accuracy * accuracy
          return true
        }

        // Heuristically determine the amount of process noise based on activity
        let processNoise = self.getProcessNoise(next.activityType)

        // Determine how much time has elapsed since last measurement
        let timeDelta = next.location.milliseconds - last.location.milliseconds

        // Ignore out-of-sequence points
        guard timeDelta > 0 else { return false }

        // Predict the next covariance
        let covariance = lastCovariance + timeDelta * processNoise * processNoise / 1000

        // Calculate the kalman gain
        let gain = covariance / (covariance + accuracy * accuracy)

        // Update the estimate based on the measurement
        let estimate = CLLocationCoordinate2D(latitude: last.location.coordinate.latitude + gain * (next.location.coordinate.latitude - last.location.coordinate.latitude),
                                              longitude: last.location.coordinate.longitude + gain * (next.location.coordinate.longitude - last.location.coordinate.longitude))

        // Update covariance
        next.covariance = (1.0 - gain) * covariance

        // Update point with estimate
        next.location = CLLocation(coordinate: estimate,
                                   altitude: next.location.altitude,
                                   horizontalAccuracy: sqrt(covariance),
                                   verticalAccuracy: next.location.verticalAccuracy,
                                   timestamp: next.location.timestamp)

        return true
      }
      .map { $0.1 }
  }

  private func getProcessNoise(_ activity: SetActivityType) -> Double {
    switch activity {
    case .stationary:
      return 0.1
    default:
      return 8.8
    }
  }

}

extension CLLocation {

  var milliseconds: TimeInterval {
    return self.timestamp.timeIntervalSince1970 * 1000
  }

}

//import Foundation
//import CoreLocation
//
///// Simple Kalman Filter for locations
//class SetPointFilter {
//
//  private var latestPoint: SetPoint?
//  private var covariance = 0.0
//
//  init() {
//    // no-op
//  }
//
//  func apply(_ point: SetPoint) -> SetPoint? {
//
//    // Measurement noise
//    let accuracy = point.location.horizontalAccuracy
//
//    // Ignore invalid measurements
//    guard accuracy > 0 && point.location.verticalAccuracy > 0 else { return nil }
//
//    // First point initialized filter
//    // When activity changes, re-initialize filter, just returning the measurement as output
//    guard let latestPoint = latestPoint, point.activityType == latestPoint.activityType else {
//      self.latestPoint = point
//      covariance = accuracy * accuracy
//      return self.latestPoint
//    }
//
//    // Heuristically determine the amount of process noise based on activity
//    let processNoise = getProcessNoise(point.activityType)
//
//    // Determine how much time has elapsed since last measurement
//    let timeDelta = point.location.milliseconds - latestPoint.location.milliseconds
//
//    // Ignore out-of-sequence points
//    guard timeDelta > 0 else { return nil }
//
//    // Predict the next covariance
//    covariance += timeDelta * processNoise * processNoise / 1000
//
//    // Calculate the kalman gain
//    let gain = covariance / (covariance + accuracy * accuracy)
//
//    // Update the estimate based on the measurement
//    let estimate = CLLocationCoordinate2D(latitude: latestPoint.location.coordinate.latitude + gain * (point.location.coordinate.latitude - latestPoint.location.coordinate.latitude),
//                                          longitude: latestPoint.location.coordinate.longitude + gain * (point.location.coordinate.longitude - latestPoint.location.coordinate.longitude))
//
//    // Update covariance
//    covariance = (1.0 - gain) * covariance
//
//    // New point becomes latest point
//    latestPoint.location = CLLocation(coordinate: estimate,
//                                      altitude: point.location.altitude,
//                                      horizontalAccuracy: sqrt(covariance),
//                                      verticalAccuracy: point.location.verticalAccuracy,
//                                      timestamp: point.location.timestamp)
//
//    return latestPoint
//  }
//
//  private func getProcessNoise(_ activity: SetActivityType) -> Double {
//    switch activity {
//    case .stationary:
//      return 0.1
//    default:
//      return 8.8
//    }
//  }
//
//}
//
//extension CLLocation {
//
//  var milliseconds: TimeInterval {
//    return self.timestamp.timeIntervalSince1970 * 1000
//  }
//  
//}
