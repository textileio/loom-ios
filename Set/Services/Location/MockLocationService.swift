import Foundation
import RxSwift
import CoreLocation

class MockLocationService: RouteProvider {
  private var subject: PublishSubject<CLLocation> = PublishSubject()
  var locationData: Observable<CLLocation> {
    return subject.asObservable()
  }

  init() {}

  func start(location: CLLocation?) {}

  func stop() {}

  func publish(_ point: CLLocation) {
    subject.onNext(point)
  }
  
}
