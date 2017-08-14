import Foundation
import RxSwift

class SyncedVisitsProvider: VisitsProvider, RouteProvider {
  var enabled: Observable<Bool> = Variable(true).asObservable()
  lazy private(set) var events: Observable<VisitsEvent> = self.eventsSubject.asObservable()
  let eventsSubject = PublishSubject<VisitsEvent>()

  var locationData: Observable<Point> = Observable.empty()

  var apiClient: SetAPIClient!
  let begin: Date
  let end: Date

  private let disposeBag = DisposeBag()

  init(start: Date, end: Date) {
    self.begin = start
    self.end = end
  }

  func start() {
    let points = apiClient.getSyncedPoints(start: begin, stop: end)
      .flatMap {
        Observable.from($0)
      }
      .share()

    let visits = points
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

    visits
      .bind { [weak self] visitsEvent in
        self?.eventsSubject.onNext(visitsEvent)
      }
      .disposed(by: disposeBag)

    let routePoints = points
      .filter { $0.type == .trip }
  }

  func start(location: Point?) {

  }

  func stop() {

  }
}
