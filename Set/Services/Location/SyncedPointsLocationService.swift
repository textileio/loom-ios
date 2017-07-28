import RxSwift
import CoreLocation

class SyncedPointsLocationService: VisitsProvider {

  var apiClient: SetAPIClient!

  lazy var events: Observable<VisitsEvent> = self.visitsSubject.asObservable()
  private let visitsSubject = PublishSubject<VisitsEvent>()

  private let begin: Date
  private let end: Date
  
  private var disposeBag = DisposeBag()
  
  private let calendar = Calendar.current
  
  func start() {

  }
  
  func stop() {
    disposeBag = DisposeBag()
  }
  
  init(start: Date, stop: Date) {
    self.begin = start
    self.end = stop
  }
}
