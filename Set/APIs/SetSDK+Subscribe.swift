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
  public func onArrival(to: SetPlaceType, eventHandler: @escaping (SetStateEvent) -> Void) {
    self.checkOutIn.arrivals.subscribe(onNext: { [weak self] arrival in
      if let arriveId = arrival.id, let place = self?.placesSketch.find(byId: arriveId) {
        switch(to) {
        case(.any):
          let stateEvent = SetStateEvent(id: place.id,
                                         location: CLLocationCoordinate2D(latitude: place.median[1],
                                                                          longitude: place.median[0]),
                                         date: arrival.start,
                                         eventType: .arrive,
                                         label: nil)
          eventHandler(stateEvent)
        case(.home):
          if let home = self?.getNamedPlace(type: .home).first, home.id == arriveId {
            let stateEvent = SetStateEvent(id: place.id,
                                           location: CLLocationCoordinate2D(
                                            latitude: place.median[1],
                                            longitude: place.median[0]),
                                           date: arrival.start,
                                           eventType: .arrive,
                                           label: home.label)
            eventHandler(stateEvent)
          }
        case(.work):
          if let works = self?.getNamedPlace(type: .work), let label = works.first?.label, works.map({ $0.id }).contains(arriveId) {
            let stateEvent = SetStateEvent(id: place.id,
                                           location: CLLocationCoordinate2D(
                                            latitude: place.median[1],
                                            longitude: place.median[0]),
                                           date: arrival.start,
                                           eventType: .arrive,
                                           label: label)
            eventHandler(stateEvent)
          }
        case(.location(let location)):
          let arrivalLocation = CLLocation(latitude: place.median[1], longitude: place.median[0])
          if arrivalLocation.distance(from: location) < 100.0 {
            var label: String? = nil
            if let home = self?.getNamedPlace(type: .home).first, home.id == arriveId {
              label = home.label
            }
            let stateEvent = SetStateEvent(id: place.id,
                                           location: arrivalLocation.coordinate,
                                           date: arrival.start,
                                           eventType: .arrive,
                                           label: label)
            eventHandler(stateEvent)
          }
        }
      }
    })
    .addDisposableTo(disposeBag)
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
  public func onDeparture(from: SetPlaceType, eventHandler: @escaping (SetStateEvent) -> Void) {
    self.checkOutIn.departures.subscribe(onNext: { [weak self] departure in
      if let departId = departure.id, let place = self?.placesSketch.find(byId: departId) {
        switch(from) {
        case(.any):
          let stateEvent = SetStateEvent(id: place.id,
                                         location: CLLocationCoordinate2D(latitude: place.median[1],
                                                                          longitude: place.median[0]),
                                         date: departure.end,
                                         eventType: .depart,
                                         label: nil)
          eventHandler(stateEvent)
        case(.home):
          if let home = self?.getNamedPlace(type: .home).first, home.id == departId {
            let stateEvent = SetStateEvent(id: place.id,
                                           location: CLLocationCoordinate2D(
                                            latitude: place.median[1],
                                            longitude: place.median[0]),
                                           date: departure.end,
                                           eventType: .depart,
                                           label: home.label)
            eventHandler(stateEvent)
          }
        case(.work):
          if let works = self?.getNamedPlace(type: .work), let label = works.first?.label, works.map({ $0.id }).contains(departId) {
            let stateEvent = SetStateEvent(id: place.id,
                                           location: CLLocationCoordinate2D(
                                            latitude: place.median[1],
                                            longitude: place.median[0]),
                                           date: departure.end,
                                           eventType: .depart,
                                           label: label)
            eventHandler(stateEvent)
          }
        case(.location(let location)):
          let departureLocation = CLLocation(latitude: place.median[1], longitude: place.median[0])
          if departureLocation.distance(from: location) < 100.0 {
            var label: String? = nil
            if let home = self?.getNamedPlace(type: .home).first, home.id == departId {
              label = home.label
            }
            let stateEvent = SetStateEvent(id: place.id,
                                           location: departureLocation.coordinate,
                                           date: departure.end,
                                           eventType: .depart,
                                           label: label)
            eventHandler(stateEvent)
          }
        }
      }
    })
    .addDisposableTo(disposeBag)
  }
}
