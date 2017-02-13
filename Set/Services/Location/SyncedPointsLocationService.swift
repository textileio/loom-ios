import RxSwift

class SyncedPointsLocationService: LocationService {
  
  lazy var locationData: Observable<SetPoint> = self.locationsSubject.asObservable()
  private let locationsSubject = PublishSubject<SetPoint>()
  
  private let userId: String
  private let begin: Date
  private let end: Date
  
  private var disposeBag = DisposeBag()
  
  private var pointCount = 0
  
  func start()  {
    SetAPIClient.instance.getSyncedPoints(forUserId: userId, start: begin, stop: end)
      .do(onNext: { [weak self] points in
        self?.pointCount = points.count
      })
      .flatMap { points in
        Observable.from(points)
      }
      .subscribe(onNext: { [weak self] point in
        self?.locationsSubject.onNext(point)
        self?.pointCount -= 1
        print("POINT COUNT = \(self?.pointCount)")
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
