import Foundation
import RxSwift
import CoreLocation

class MockLocationService: LocationService {
  private var subject: PublishSubject<CLLocation> = PublishSubject()
  var locationData: Observable<CLLocation> {
    return subject.asObservable()
  }

  init() {}

  func start() {}

  func stop() {}

  func publish(_ point: CLLocation) {
    subject.onNext(point)
  }
  
}
