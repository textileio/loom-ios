import CoreLocation

public final class SetPoint {
  public let location: CLLocation
  public let activityType: SetActivityType
  
  init(location: CLLocation, activityType: SetActivityType) {
    self.location = location
    self.activityType = activityType
  }
}
