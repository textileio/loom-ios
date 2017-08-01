import RxSwift
import CoreLocation

public protocol RouteProvider {
  var locationData: Observable<Point> { get }
  func start(location: Point?)
  func stop()
}
