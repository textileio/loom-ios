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
        guard let `self` = self else { return }
        print("Got \(points.count) points")
        var i = 0
        func publish(_ point: SetPoint, completion: @escaping () -> Void) {
          DispatchQueue.main.asyncAfter(deadline: .now() + 0.01) {
            self.locationsSubject.onNext(point)
            print("published: \(i)")
            completion()
          }
        }
        func publishCompletion() {
          if i < points.count {
            publish(points[i], completion: publishCompletion)
            i += 1
          } else {
            self.locationsSubject.onCompleted()
          }
        }
        publishCompletion()
      })
      .subscribe {}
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
