import Foundation
import CoreLocation
import RxSwift

public protocol LocationService {
  var locationData: Observable<SetPoint> { get }
  func start()
  func stop()
}
