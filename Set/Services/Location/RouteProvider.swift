import RxSwift
import CoreLocation

public protocol RouteProvider {
  var locationData: Observable<CLLocation> { get }
  func start(location: CLLocation?)
  func stop()
}
