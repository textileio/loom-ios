import Foundation
import CoreLocation
import CoreMotion
import RxSwift

class MockLocationService: LocationService {
  private var subject: PublishSubject<SetPoint> = PublishSubject()
  var locationData: Observable<SetPoint> {
    get {
      return subject.asObservable()
    }
  }

  init() {}

  func start() {}

  func stop() {}

  func publish(_ point: SetPoint) {
    subject.onNext(point)
  }
  
}
