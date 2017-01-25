import Foundation
import CoreLocation
import RxSwift

public protocol LocationService {
  var locationData: Observable<(CLLocation, SetActivityType)> { get }
  func start()
  func stop()
}
