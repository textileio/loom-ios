import CoreLocation

public final class SetPoint {
  let location: CLLocation
  let activityType: SetActivityType
  
  init(location: CLLocation, activityType: SetActivityType) {
    self.location = location
    self.activityType = activityType
  }
}
