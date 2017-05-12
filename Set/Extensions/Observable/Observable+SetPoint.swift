import Foundation
import RxSwift
import CoreLocation

extension ObservableType where Self.E == SetPoint {

  private var MinNonStationaryDistance: Double { return 50.0 }

  private func getProcessNoise(_ activity: SetActivityType) -> Double {
    switch activity {
    case .stationary:
      return 0.1
    default:
      return 8.8
    }
  }

  /// Simple Kalman Filter for SetPoints
  func kalmanFilter() -> Observable<SetPoint> {

    return self
      .scan([SetPoint]()) { lasts, next in
        if let last = lasts.last {
          return [last, next]
        } else {
          return [next, next]
        }
      }
      .filter { points in
        guard let last = points.first, let next = points.last else {
          return false
        }

        // Measurement noise
        let accuracy = next.location.horizontalAccuracy

        // Ignore invalid measurements
        guard accuracy > 0 && next.location.verticalAccuracy >= 0 else { return false }

        // Determine how much time has elapsed since last measurement
        let timeDelta = next.location.milliseconds - last.location.milliseconds

        // Ignore out-of-sequence points
        guard timeDelta > 0 else { return false }

        // First point initializes filter
        guard last.covariance > 0 && timeDelta < 300 * 1000 else {
          next.filteredLocation = next.location
          next.covariance = accuracy * accuracy
          next.activityLength = -1
          return false
        }

        // Heuristically determine the amount of process noise based on activity
        let processNoise: Double
        if last.activityType != .stationary && next.activityType == .stationary {
          // Avoid "dragging" points from last moving point to current stationary
          processNoise = self.getProcessNoise(last.activityType)
        } else {
          processNoise = self.getProcessNoise(next.activityType)
        }

        // Predict the next covariance
        let covariance = last.covariance + timeDelta * processNoise * processNoise / 1000

        // Calculate the kalman gain
        let gain = covariance / (covariance + accuracy * accuracy)

        // Update the estimate based on the measurement
        let estimate = CLLocationCoordinate2D(latitude: last.filteredLocation.coordinate.latitude + gain * (next.location.coordinate.latitude - last.filteredLocation.coordinate.latitude),
                                              longitude: last.filteredLocation.coordinate.longitude + gain * (next.location.coordinate.longitude - last.filteredLocation.coordinate.longitude))

        // Update covariance
        next.covariance = (1.0 - gain) * covariance

        // Update point with estimate
        next.filteredLocation = CLLocation(coordinate: estimate,
                                           altitude: next.location.altitude,
                                           horizontalAccuracy: sqrt(covariance),
                                           verticalAccuracy: next.location.verticalAccuracy,
                                           course: next.location.course,
                                           speed: next.location.speed,
                                           timestamp: next.location.timestamp)

        // Hold on to this for comparison below since it may be reset by an activity change
        let lastActivityLength = last.activityLength

        // Second point initializes activity handling
        if last.activityLength < 0 {
          next.activityOrigin = next.filteredLocation.coordinate
          next.activityLength = 0
          return false

          // Update actvity origin when activity changes
        } else if next.activityType != last.activityType {
          next.activityOrigin = last.filteredLocation.coordinate
          last.activityLength = 0

          // Otherwise, maintain the same activity origin
        } else {
          next.activityOrigin = last.activityOrigin
        }

        // Calculate absolute distance from current origin
        let distanceFromOrigin: CLLocationDistance = CLLocation(latitude: next.activityOrigin.latitude,
                                                                longitude: next.activityOrigin.longitude).distance(from: next.filteredLocation)

        // Calculate total distance traveled from current origin
        let distanceTraveled: CLLocationDistance = next.filteredLocation.distance(from: last.filteredLocation)
        next.activityLength = last.activityLength + distanceTraveled

        // Calculate distance from last point
        let distanceFromLast: CLLocationDistance = last.filteredLocation.distance(from: next.filteredLocation)

        // Not moving or moving but not recognized by activity
        if next.activityType == .stationary && next.filteredLocation.speed < 2 {
          next.suitability = .place

        // Moving slow
        } else if (next.activityType == .walking || next.activityType == .running)

          // The first walking/running point after automotive it typically never suitable for places
          && last.activityType != .automotive

          // Attempt to allow new places to form while walking/running
          && ((distanceFromOrigin / next.activityLength < 0.5 && distanceFromLast < last.covariance)

          // Attempt to include walking/running within an existing place
          || (distanceFromOrigin < last.covariance && lastActivityLength > 0)) {
          next.suitability = .place

        // Moving fast
        } else {
          next.suitability = .nonplace
        }

        return true
      }
      .map { $0.last! }
  }

  /// Filter for points that can be used in Places
  func filterForPlaceness() -> Observable<SetPoint> {
    return self.filter { $0.suitability == .place }
  }

  /// Filter for points that may indicate a departure
  func filterForDeparture() -> Observable<SetPoint> {
    return self.filter { $0.suitability == .nonplace }
  }
}
