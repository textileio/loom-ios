import Foundation

//internal final class SyncedVisitsProvider: VisitsProvider, RouteProvider, WifiVisitsProvider {
//
//  private enum RecordType: Comparable {
//    case point(value: Point)
//    case wifi(value: WifiVisitsEvent)
//
//    var timestamp: Date {
//      switch self {
//      case .point(let value):
//        return value.recordTime
//      case .wifi(let value):
//        return value.action.primaryTimestamp
//      }
//    }
//
//    public static func <(lhs: RecordType, rhs: RecordType) -> Bool {
//      return lhs.timestamp < rhs.timestamp
//    }
//
//    public static func <=(lhs: RecordType, rhs: RecordType) -> Bool {
//      return lhs.timestamp <= rhs.timestamp
//    }
//
//    public static func >=(lhs: RecordType, rhs: RecordType) -> Bool {
//      return lhs.timestamp >= rhs.timestamp
//    }
//
//    public static func >(lhs: RecordType, rhs: RecordType) -> Bool {
//      return lhs.timestamp > rhs.timestamp
//    }
//
//    public static func ==(lhs: RecordType, rhs: RecordType) -> Bool {
//      return lhs.timestamp == rhs.timestamp
//    }
//  }
//
//  lazy private(set) var enabled: Observable<Bool> = self.gpsEnabled.asObservable()
//  let gpsEnabled = Variable(true)
//  lazy private(set) var events: Observable<VisitsEvent> = self.eventsSubject.asObservable()
//  let eventsSubject = PublishSubject<VisitsEvent>()
//
//  lazy private(set) var locationData: Observable<Point> = self.locationSubject.asObservable()
//  let locationSubject = PublishSubject<Point>()
//
//  var arrivalWifiRecord = Variable<WifiRecord?>(nil)
//  var latestWifiRecord = Variable<WifiRecord?>(nil)
//  var detectedPairs: Variable<(WifiRecord, WifiRecord)?> = Variable(nil)
//
//  lazy private(set) var wifiVisitEvents: Observable<WifiVisitsEvent> = self.wifiVisitEventsSubject
//    .asObservable()
//  let wifiVisitEventsSubject = PublishSubject<WifiVisitsEvent>()
//
//  var apiClient: SetAPIClient!
//  let begin: Date
//  let end: Date
//
//  private let disposeBag = DisposeBag()
//
//  init(start: Date, end: Date) {
//    self.begin = start
//    self.end = end
//  }
//
//  func start() {
//
//    let scheduler = SerialDispatchQueueScheduler(internalSerialQueueName: "ReplayQueue")
//
//    let request = gpsEnabled.value ?
//      apiClient.getStreamData(start: begin, stop: end, types: .gpsEvent, .wifiEvent) :
//      apiClient.getStreamData(start: begin, stop: end, types: .wifiEvent)
//
//    let pointResults = request
//      .map { $0.gpsEvents.map { RecordType.point(value: $0) } }
//
//    let wifiVisitEventResults = request
//      .map { $0.wifiEvents.map { RecordType.wifi(value: $0) } }
//
//    let combined = Observable.zip(pointResults, wifiVisitEventResults) { ($0 + $1).sorted() }
//
//    let throttled = combined
//      .flatMap {
//        Observable.from($0)
//      }
//      .observeOn(scheduler)
//      .map { recordType -> RecordType in
//        Thread.sleep(forTimeInterval: 1)
//        ManualNowProvider.currentDate = recordType.timestamp
//        return recordType
//      }
//      .share()
//
//    let points = throttled
//      .filter { recordType in
//        if case .point = recordType {
//          return true
//        } else {
//          return false
//        }
//      }
//      .map { recordType -> Point in
//        if case .point(let point) = recordType {
//          return point
//        } else {
//          throw SetError.jsonDecodingError
//        }
//      }
//      .share()
//
//    let wifiVisitEvents = throttled
//      .filter { recordType in
//        if case .wifi = recordType {
//          return true
//        } else {
//          return false
//        }
//      }
//      .map { recordType -> WifiVisitsEvent in
//        if case .wifi(let wifiVisitEvent) = recordType {
//          return wifiVisitEvent
//        } else {
//          throw SetError.jsonDecodingError
//        }
//      }
//      .share()
//
//    points
//      .filter { ($0.type == .arrival || $0.type == .departure) }
//      .map { point -> VisitsEvent in
//        switch point.type {
//        case .arrival:
//          let action = VisitsAction.arrive(time: point.location.timestamp)
//          return VisitsEvent(action: action, coordinate: point.location.coordinate, horizontalAccuracy: point.location.horizontalAccuracy)
//        default:
//          let action = VisitsAction.depart(arrivalTime: point.secondaryTimestamp, departureTime: point.location.timestamp)
//          return VisitsEvent(action: action, coordinate: point.location.coordinate, horizontalAccuracy: point.location.horizontalAccuracy)
//        }
//      }
//      .bind { [weak self] visitsEvent in
//        self?.eventsSubject.onNext(visitsEvent)
//      }
//      .disposed(by: disposeBag)
//
//    points
//      .filter { $0.type == .trip }
//      .bind { [weak self] point in
//        self?.locationSubject.onNext(point)
//      }
//      .disposed(by: disposeBag)
//
//    wifiVisitEvents
//      .bind { [weak self] event in
//        switch(event.action) {
//        case .arrive(let time):
//          self?.latestWifiRecord.value  = WifiRecord(bssid: event.bssid, ssid: event.ssid, recordDate: time)
//          self?.arrivalWifiRecord.value = WifiRecord(bssid: event.bssid, ssid: event.ssid, recordDate: time)
//        case .depart:
//          self?.latestWifiRecord.value = nil
//          self?.arrivalWifiRecord.value = nil
//        }
//        // Event update must come AFTER update of state variables
//        self?.wifiVisitEventsSubject.onNext(event)
//      }
//      .disposed(by: disposeBag)
//  }
//
//  func start(location: Point?) {
//
//  }
//
//  func stop() {
//
//  }
//
//  func update() {
//
//  }
//}
