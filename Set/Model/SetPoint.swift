import CoreLocation

public final class SetPoint {
  public var location: CLLocation
  public let activityType: SetActivityType
  
  init(location: CLLocation, activityType: SetActivityType) {
    self.location = location
    self.activityType = activityType
  }
}
