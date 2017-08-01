import Foundation
import RxSwift
import CoreLocation

class MockLocationService: RouteProvider {
  private var subject: PublishSubject<Point> = PublishSubject()
  var locationData: Observable<Point> {
    return subject.asObservable()
  }

  init() {}

  func start(location: Point?) {}

  func stop() {}

  func publish(_ point: Point) {
    subject.onNext(point)
  }
  
}
