import Foundation
import RxSwift

class SyncedVisitsProvider: VisitsProvider, RouteProvider {
  var enabled: Observable<Bool> = Variable(true).asObservable()
  lazy private(set) var events: Observable<VisitsEvent> = self.eventsSubject.asObservable()
  let eventsSubject = PublishSubject<VisitsEvent>()

  lazy private(set) var locationData: Observable<Point> = self.locationSubject.asObservable()
  let locationSubject = PublishSubject<Point>()

  var apiClient: SetAPIClient!
  let begin: Date
  let end: Date

  private let disposeBag = DisposeBag()

  init(start: Date, end: Date) {
    self.begin = start
    self.end = end
  }

  func start() {

    nowProvider = ControllerdNowProvider.self

    let pointsScheduler = SerialDispatchQueueScheduler(internalSerialQueueName: "PointsQueue")

    let points = apiClient.getSyncedPoints(start: begin, stop: end)
      .flatMap {
        Observable.from($0)
      }
      .observeOn(pointsScheduler)
      .map { point -> Point in
        ControllerdNowProvider.currentDate = point.location.timestamp
        Thread.sleep(forTimeInterval: 1)
        return point
      }
      .share()

    points
      .filter { ($0.type == .arrival || $0.type == .departure) }
      .map { point -> VisitsEvent in
        switch point.type {
        case .arrival:
          let action = VisitsAction.arrive(time: point.location.timestamp)
          return VisitsEvent(action: action, coordinate: point.location.coordinate, horizontalAccuracy: point.location.horizontalAccuracy)
        default:
          let action = VisitsAction.depart(arrivalTime: point.secondaryTimestamp, departureTime: point.location.timestamp)
          return VisitsEvent(action: action, coordinate: point.location.coordinate, horizontalAccuracy: point.location.horizontalAccuracy)
        }
      }
      .bind { [weak self] visitsEvent in
        self?.eventsSubject.onNext(visitsEvent)
      }
      .disposed(by: disposeBag)

    points
      .filter { $0.type == .trip }
      .bind { [weak self] point in
        self?.locationSubject.onNext(point)
      }
      .disposed(by: disposeBag)
  }

  func start(location: Point?) {

  }

  func stop() {
    nowProvider = RealTimeNowProvider.self
  }
}
