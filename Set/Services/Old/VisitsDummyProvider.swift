//import Foundation
//import CoreLocation
//
//func simulationGPSData(_ refDate: Double = 504576000.0) -> [VisitsEvent] {
//return [
//  VisitsEvent.init(
//    action: .arrive(time: Date(timeIntervalSinceReferenceDate: refDate).addingTimeInterval(60*60*0)),
//    coordinate: CLLocationCoordinate2D(
//      latitude: 0,
//      longitude: 0
//    ),
//    horizontalAccuracy: 5
//  ),
//  VisitsEvent.init(
//    action: .depart(arrivalTime: Date(timeIntervalSinceReferenceDate: refDate).addingTimeInterval(60*60*0), departureTime: Date(timeIntervalSinceReferenceDate: refDate).addingTimeInterval(60*60*1)),
//    coordinate: CLLocationCoordinate2D(
//      latitude: 0,
//      longitude: 0
//    ),
//    horizontalAccuracy: 5
//  ),
//  VisitsEvent.init(
//    action: .arrive(time: Date(timeIntervalSinceReferenceDate: refDate).addingTimeInterval(60*60*2)),
//    coordinate: CLLocationCoordinate2D(
//      latitude: 1,
//      longitude: 1
//    ),
//    horizontalAccuracy: 5
//  ),
//  VisitsEvent.init(
//    action: .depart(arrivalTime: Date(timeIntervalSinceReferenceDate: refDate).addingTimeInterval(60*60*2), departureTime: Date(timeIntervalSinceReferenceDate: refDate).addingTimeInterval(60*60*3)),
//    coordinate: CLLocationCoordinate2D(
//      latitude: 1,
//      longitude: 1
//    ),
//    horizontalAccuracy: 5
//  ),
//  VisitsEvent.init(
//    action: .arrive(time: Date(timeIntervalSinceReferenceDate: refDate).addingTimeInterval(60*60*4)),
//    coordinate: CLLocationCoordinate2D(
//      latitude: 0,
//      longitude: 0
//    ),
//    horizontalAccuracy: 5
//  ),
//  VisitsEvent.init(
//    action: .depart(arrivalTime: Date(timeIntervalSinceReferenceDate: refDate).addingTimeInterval(60*60*4), departureTime: Date(timeIntervalSinceReferenceDate: refDate).addingTimeInterval(60*60*5)),
//    coordinate: CLLocationCoordinate2D(
//      latitude: 0,
//      longitude: 0
//    ),
//    horizontalAccuracy: 5
//  ),
//  VisitsEvent.init(
//    action: .arrive(time: Date(timeIntervalSinceReferenceDate: refDate).addingTimeInterval(60*60*6)),
//    coordinate: CLLocationCoordinate2D(
//      latitude: 2,
//      longitude: 2
//    ),
//    horizontalAccuracy: 5
//  ),
//  VisitsEvent.init(
//    action: .depart(arrivalTime: Date(timeIntervalSinceReferenceDate: refDate).addingTimeInterval(60*60*6), departureTime: Date(timeIntervalSinceReferenceDate: refDate).addingTimeInterval(60*60*7)),
//    coordinate: CLLocationCoordinate2D(
//      latitude: 2,
//      longitude: 2
//    ),
//    horizontalAccuracy: 5
//  )
//  ]
//}

//internal final class VisitsDummyProvider: VisitsSimulation {
//  var data = simulationGPSData()
//
//  lazy private(set) var enabled: Observable<Bool> = self.enabledVariable
//    .asObservable()
//    .distinctUntilChanged()
//  let enabledVariable = Variable(true)
//
//  lazy private(set) var events: Observable<VisitsEvent> = self.eventsVariable
//    .asObservable()
//    .filter { $0 != nil }
//    .map { $0! }
//  let eventsVariable = Variable<VisitsEvent?>(nil)
//
//  func start() {
//
//  }
//
//  func stop() {
//
//  }
//
//  func resetData() {
//    data = simulationGPSData(504576000.0 + 60*60*7)
//  }
//
//  func simulate() -> Bool {
//    if data.count > 0 {
//      let event = data.remove(at: 0)
//      eventsVariable.value = event
//      return true
//    }
//    return false
//  }
//}
