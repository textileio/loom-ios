import Foundation
import CoreLocation
import RxSwift

class VisitsDummyProvider: VisitsSimulation {
  var data = [
    VisitsEvent.init(
      action: .arrive(time: Date(timeIntervalSinceReferenceDate: 504576000.0).addingTimeInterval(60*60*0)),
      coordinate: CLLocationCoordinate2D(
        latitude: 0,
        longitude: 0
      ),
      horizontalAccuray: 5
    ),
    VisitsEvent.init(
      action: .depart(arrivalTime: Date(timeIntervalSinceReferenceDate: 504576000.0).addingTimeInterval(60*60*0), departureTime: Date().addingTimeInterval(60*60*1)),
      coordinate: CLLocationCoordinate2D(
        latitude: 0,
        longitude: 0
      ),
      horizontalAccuray: 5
    ),
    VisitsEvent.init(
      action: .arrive(time: Date(timeIntervalSinceReferenceDate: 504576000.0).addingTimeInterval(60*60*2)),
      coordinate: CLLocationCoordinate2D(
        latitude: 1,
        longitude: 1
      ),
      horizontalAccuray: 5
    ),
    VisitsEvent.init(
      action: .depart(arrivalTime: Date(timeIntervalSinceReferenceDate: 504576000.0).addingTimeInterval(60*60*2), departureTime: Date().addingTimeInterval(60*60*3)),
      coordinate: CLLocationCoordinate2D(
        latitude: 1,
        longitude: 1
      ),
      horizontalAccuray: 5
    ),
    VisitsEvent.init(
      action: .arrive(time: Date(timeIntervalSinceReferenceDate: 504576000.0).addingTimeInterval(60*60*4)),
      coordinate: CLLocationCoordinate2D(
        latitude: 2,
        longitude: 2
      ),
      horizontalAccuray: 5
    ),
    VisitsEvent.init(
      action: .depart(arrivalTime: Date(timeIntervalSinceReferenceDate: 504576000.0).addingTimeInterval(60*60*4), departureTime: Date().addingTimeInterval(60*60*5)),
      coordinate: CLLocationCoordinate2D(
        latitude: 2,
        longitude: 2
      ),
      horizontalAccuray: 5
    ),
    VisitsEvent.init(
      action: .arrive(time: Date(timeIntervalSinceReferenceDate: 504576000.0).addingTimeInterval(60*60*6)),
      coordinate: CLLocationCoordinate2D(
        latitude: 0,
        longitude: 0
      ),
      horizontalAccuray: 5
    ),
    VisitsEvent.init(
      action: .depart(arrivalTime: Date(timeIntervalSinceReferenceDate: 504576000.0).addingTimeInterval(60*60*6), departureTime: Date().addingTimeInterval(60*60*7)),
      coordinate: CLLocationCoordinate2D(
        latitude: 0,
        longitude: 0
      ),
      horizontalAccuray: 5
    )
  ]

  lazy private(set) var events: Observable<VisitsEvent> = self.eventsVariable
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
  let eventsVariable = Variable<VisitsEvent?>(nil)

  func start() {
    data.forEach { event in
      eventsVariable.value = event
    }
  }

  func stop() {

  }

  func simulate() -> Bool {
    if data.count > 0 {
      let event = data.remove(at: 0)
      eventsVariable.value = event
      return true
    }
    return false
  }
}
