import Foundation
import CoreLocation

public extension SetSDK {

  /**
   Subscription method for user arrival to known locations and stopovers.

   - parameter to: the target SetPlaceType to add subscription.
   - parameter eventHandler: a closure that will receive a SetStateEvent at the moment of arrival to a known location or stopover.

   - returns: Void

   - .home: For subscribing to only departures from user's home location
   - .any: For subscribing to all departures
   
   Example:
   
       SetSDK.onArrival(to: SetPlaceType) { event in print("New arrival") }
   */
  public func onArrival(to: PlaceType, eventHandler: @escaping (StateEvent) -> Void) {
    locationState.completedTrips
      .bind { [weak self] tripSummary in
        let place = tripSummary.endPlace
        let arriveId = place.id
        let time = tripSummary.endTimestamp

        switch(to) {
        case(.any):
          let stateEvent = StateEvent(
            id: arriveId,
            location: CLLocationCoordinate2D(
              latitude: place.median[1],
              longitude: place.median[0]
            ),
            date: time,
            eventAction: .enter,
            label: nil
          )
          eventHandler(stateEvent)
        case(.home):
          guard let home = self?.getNamedPlace(type: .home).first, home.id == arriveId else { return }
          let stateEvent = StateEvent(
            id: place.id,
            location: CLLocationCoordinate2D(
              latitude: place.median[1],
              longitude: place.median[0]
            ),
            date: time,
            eventAction: .enter,
            label: home.label
          )
          eventHandler(stateEvent)
        case(.work):
          guard let works = self?.getNamedPlace(type: .work).map({ $0.id }), works.contains(arriveId) else { return }
          let stateEvent = StateEvent(
            id: place.id,
            location: CLLocationCoordinate2D(
              latitude: place.median[1],
              longitude: place.median[0]
            ),
            date: time,
            eventAction: .enter,
            label: place.label
          )
          eventHandler(stateEvent)
        case(.location(let location)):
          let arrivalLocation = CLLocation(latitude: place.median[1], longitude: place.median[0])
          guard arrivalLocation.distance(from: location) < 100.0 else { return }
          var label: String? = nil
          if let home = self?.getNamedPlace(type: .home).first, home.id == arriveId {
            label = home.label
          }
          let stateEvent = StateEvent(
            id: place.id,
            location: arrivalLocation.coordinate,
            date: time,
            eventAction: .enter,
            label: label
          )
          eventHandler(stateEvent)
        }
      }
      .disposed(by: disposeBag)
  }

  /**
   Subscription method for user departure to known locations and stopovers.

   - parameter from: the target SetPlaceType to add subscription.
   - parameter eventHandler: a closure that will receive a SetStateEvent at the moment of departure from a known location or stopover.
   
   - returns: Void

   - .home: For subscribing to only departures from user's home location
   - .any: For subscribing to all departures 
   
   Example:
  
       SetSDK.onDeparture(from: SetPlaceType) { event in print("New departure") }
  */
  public func onDeparture(from: PlaceType, eventHandler: @escaping (StateEvent) -> Void) {
    locationState.completedDwells
      .bind { [weak self] dwellSummary in
        let place = dwellSummary.place
        let departId = place.id
        switch(from) {
        case(.any):
          let stateEvent = StateEvent(
            id: place.id,
            location: CLLocationCoordinate2D(
              latitude: place.median[1],
              longitude: place.median[0]
            ),
            date: dwellSummary.endTimestamp,
            eventAction: .exit,
            label: place.label
          )
          eventHandler(stateEvent)
        case(.home):
          guard let home = self?.getNamedPlace(type: .home).first, home.id == departId else { return }
          let stateEvent = StateEvent(
            id: place.id,
            location: CLLocationCoordinate2D(
              latitude: place.median[1],
              longitude: place.median[0]
            ),
            date: dwellSummary.endTimestamp,
            eventAction: .exit,
            label: home.label
          )
          eventHandler(stateEvent)
        case(.work):
          guard let works = self?.getNamedPlace(type: .work).map({ $0.id }), works.contains(departId) else { return }
          let stateEvent = StateEvent(
            id: place.id,
            location: CLLocationCoordinate2D(
              latitude: place.median[1],
              longitude: place.median[0]
            ),
            date: dwellSummary.endTimestamp,
            eventAction: .exit,
            label: place.label
          )
          eventHandler(stateEvent)
        case(.location(let location)):
          let departureLocation = CLLocation(latitude: place.median[1], longitude: place.median[0])
          guard departureLocation.distance(from: location) < 100.0 else { return }
          var label: String? = nil
          if let home = self?.getNamedPlace(type: .home).first, home.id == departId {
            label = home.label
          }
          let stateEvent = StateEvent(
            id: place.id,
            location: departureLocation.coordinate,
            date: dwellSummary.endTimestamp,
            eventAction: .exit,
            label: label
          )
          eventHandler(stateEvent)
        }
      }
      .disposed(by: disposeBag)
  }
}
