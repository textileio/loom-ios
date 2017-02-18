import RxSwift

public protocol LocationService {
  var locationData: Observable<SetPoint> { get }
  func start() -> Void
  func stop() -> Void
}
