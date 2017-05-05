import CoreLocation

public final class SetPoint {
  public var location: CLLocation
  public let activityType: SetActivityType
  public let covariance: Double?
  
  init(location: CLLocation, activityType: SetActivityType, covariance: Double? = nil) {
    self.location = location
    self.activityType = activityType
    self.covariance = covariance
  }
}
