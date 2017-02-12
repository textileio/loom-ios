import RxSwift

class SyncedPointsLocationService: LocationService {
  
  lazy var locationData: Observable<SetPoint> = self.locationsSubject.asObservable()
  private let locationsSubject = PublishSubject<SetPoint>()
  
  private let userId: String
  private let begin: Date
  private let end: Date
  
  private var disposeBag = DisposeBag()
  
  func start()  {
    SetAPIClient.instance.getSyncedPoints(forUserId: userId, start: begin, stop: end)
      .subscribe(onNext: { [weak self] point in
        self?.locationsSubject.onNext(point)
      }, onCompleted: { [weak self] in
        self?.locationsSubject.onCompleted()
      })
      .addDisposableTo(disposeBag)
  }
  
  func stop() {
    disposeBag = DisposeBag()
  }
  
  init(userId: String, start: Date, stop: Date) {
    self.userId = userId
    self.begin = start
    self.end = stop
  }
}
