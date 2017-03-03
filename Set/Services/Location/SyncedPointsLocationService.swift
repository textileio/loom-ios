import RxSwift

class SyncedPointsLocationService: LocationService {
  
  lazy var locationData: Observable<SetPoint> = self.locationsSubject.asObservable()
  private let locationsSubject = PublishSubject<SetPoint>()
  
  private let userId: String
  private let begin: Date
  private let end: Date
  
  private var disposeBag = DisposeBag()
  
  private let calendar = Calendar.current
  
  func start()  {
    SetAPIClient.instance.getSyncedPoints(forClientId: "ASdf", andUserId: userId, start: begin, stop: end)
      .do(onNext: { [weak self] points in
        guard let `self` = self else { return }
        print("Got \(points.count) points")
        var i = 0
        func publish(_ point: SetPoint, delay: Double, completion: @escaping () -> Void) {
          DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            self.locationsSubject.onNext(point)
            if i % 100 == 0 {
              print("published: \(i)")
            }
            completion()
          }
        }
        func publishCompletion() {
          if i < points.count {
            let date = points[i].location.timestamp
            let seconds = date.timeIntervalSince(self.calendar.startOfDay(for: date))
            let delay = seconds > 2 * 60 * 60 && seconds < 7 * 60 * 60 ? 0.001 : 0.01 // motor through 2-7am
            publish(points[i], delay: delay, completion: publishCompletion)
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
