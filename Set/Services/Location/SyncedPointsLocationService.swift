import RxSwift
import CoreLocation

class SyncedPointsLocationService: RouteProvider {

  var apiClient: SetAPIClient!

  lazy var locationData: Observable<CLLocation> = self.locationsSubject.asObservable()
  private let locationsSubject = PublishSubject<CLLocation>()

  private let begin: Date
  private let end: Date
  
  private var disposeBag = DisposeBag()
  
  private let calendar = Calendar.current
  
  func start(location: CLLocation?) {

  }
  
  func stop() {
    disposeBag = DisposeBag()
  }
  
  init(start: Date, stop: Date) {
    self.begin = start
    self.end = stop
  }
}
