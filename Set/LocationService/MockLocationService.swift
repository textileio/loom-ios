import Foundation
import CoreLocation
import CoreMotion
import RxSwift

class MockLocationService: LocationService {
  private var data: [(CLLocation, SetActivityType)]
  private var subject: PublishSubject<(CLLocation, SetActivityType)>
  var locationData: Observable<(CLLocation, SetActivityType)> {
    get {
      return subject.asObservable()
    }
  }

  init(data: [(CLLocation, SetActivityType)]) {
    self.data = data
    self.subject = PublishSubject()
  }

  func start() {}

  func stop() {}

  func next() {
//    subject.onNext([data.removeFirst()])
  }
  
}
