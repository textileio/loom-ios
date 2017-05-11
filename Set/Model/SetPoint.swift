import CoreLocation

public final class SetPoint {

  public enum Suitability: Int {
    case nonplace = 0
    case place = 1
  }

  public let activityType: SetActivityType
  public let location: CLLocation
  public var filteredLocation: CLLocation
  public var covariance: Double
  public var activityOrigin: CLLocationCoordinate2D
  public var activityLength: CLLocationDistance
  public var suitability: Suitability
  
  init(location: CLLocation, activityType: SetActivityType) {
    self.location = location
    self.activityType = activityType
    self.filteredLocation = location
    self.covariance = -1
    self.activityOrigin = location.coordinate
    self.activityLength = -1
    self.suitability = .nonplace
  }
}
