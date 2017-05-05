import Foundation
import CoreLocation

/// Simple Kalman Filter for locations
class SetPointFilter {

  private var latestPoint: SetPoint?
  private var covariance = 0.0

  init() {
    // no-op
  }

  func apply(_ point: SetPoint) -> SetPoint? {

    // Measurement noise
    let accuracy = point.location.horizontalAccuracy

    // Ignore invalid measurements
    guard accuracy > 0 && point.location.verticalAccuracy > 0 else {
      return nil
    }

    // First point initialized filter
    // When activity changes, re-initialize filter, just returning the measurement as output
    guard let latestPoint = latestPoint, point.activityType == latestPoint.activityType else {
      self.latestPoint = point
      covariance = accuracy * accuracy
      return self.latestPoint
    }

    // Heuristically determine the amount of process noise based on activity
    let processNoise = getProcessNoise(point.activityType)

    // Determine how much time has elapsed since last measurement
    let timeDelta = point.location.milliseconds - latestPoint.location.milliseconds

    // Ignore out-of-sequence points
    guard timeDelta > 0 else {
      return nil
    }

    // Predict the next covariance
    covariance += timeDelta * processNoise * processNoise / 1000

    // Calculate the kalman gain
    let gain = covariance / (covariance + accuracy * accuracy)

    // Update the estimate based on the measurement
    let estimate = CLLocationCoordinate2D(latitude: latestPoint.location.coordinate.latitude + gain * (point.location.coordinate.latitude - latestPoint.location.coordinate.latitude),
                                          longitude: latestPoint.location.coordinate.longitude + gain * (point.location.coordinate.longitude - latestPoint.location.coordinate.longitude))

    // Update covariance
    covariance = (1.0 - gain) * covariance

    // New point becomes latest point
    latestPoint.location = CLLocation(coordinate: estimate,
                                      altitude: point.location.altitude,
                                      horizontalAccuracy: sqrt(covariance),
                                      verticalAccuracy: point.location.verticalAccuracy,
                                      timestamp: point.location.timestamp)

    return latestPoint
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
