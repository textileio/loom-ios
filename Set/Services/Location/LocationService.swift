import RxSwift
import CoreLocation

public protocol LocationService {
  var locationData: Observable<CLLocation> { get }
  func start()
  func stop()
}
