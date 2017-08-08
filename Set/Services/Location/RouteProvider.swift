import RxSwift
import CoreLocation

internal protocol RouteProvider {
  var locationData: Observable<Point> { get }
  func start(location: Point?)
  func stop()
}
