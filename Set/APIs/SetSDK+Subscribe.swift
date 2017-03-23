import Foundation
import CoreLocation

public extension SetSDK {

  /**
   Subscription method for user arrival to known locations and stopovers.

   - parameter to: the target SetPlaceType to add subscription.
   - parameter completionHandler: a SetStateEvent

   - returns: SetStateEvent at the moment of arrival to a known location or stopover.

   - .home: For subscribing to only departures from user's home location
   - .any: For subscribing to all departures
   
   Example:
   
       SetSDK.onArrival(to: SetPlaceType) { event in print("New arrival") }
   */
  public func onArrival(to: SetPlaceType, completionHandler: @escaping (SetStateEvent) -> Void) {
    self.checkOutIn.arrivals.subscribe(onNext: { [weak self] arrival in
      if let arriveId = arrival.id, let place = self?.placesSketch.find(byId: arriveId) {
        switch(to) {
        case(.any):
          let stateEvent = SetStateEvent(id: place.id,
                               location: CLLocationCoordinate2D(
                                latitude: place.median[1],
                                longitude: place.median[0]),
                               date: arrival.start,
                               eventType: .arrive,
                               label: nil)
          completionHandler(stateEvent)
        case(.home):
          if let home = self?.getNamedPlace(.home), home.id == arriveId {
            let stateEvent = SetStateEvent(id: place.id,
                                           location: CLLocationCoordinate2D(
                                            latitude: place.median[1],
                                            longitude: place.median[0]),
                                           date: arrival.start,
                                           eventType: .arrive,
                                           label: home.label)
            completionHandler(stateEvent)
          }
        }
      }
    })
    .addDisposableTo(disposeBag)
  }

  
  /**
   Subscription method for user departure to known locations and stopovers.

   - parameter from: the target SetPlaceType to add subscription.
   - parameter completionHandler: a SetStateEvent
   
   - returns: SetStateEvent at the moment of departure from a known location or stopover.

   - .home: For subscribing to only departures from user's home location
   - .any: For subscribing to all departures 
   
   Example:
  
       SetSDK.onDeparture(from: SetPlaceType) { event in print("New departure") }
  */
  public func onDeparture(from: SetPlaceType, completionHandler: @escaping (SetStateEvent) -> Void) {
    self.checkOutIn.departures.subscribe(onNext: { [weak self] departure in
      if let departId = departure.id, let place = self?.placesSketch.find(byId: departId) {
        switch(from) {
        case(.any):
          let stateEvent = SetStateEvent(id: place.id,
                                         location: CLLocationCoordinate2D(
                                          latitude: place.median[1],
                                          longitude: place.median[0]),
                                         date: departure.end,
                                         eventType: .depart,
                                         label: nil)
          completionHandler(stateEvent)
        case(.home):
          if let home = self?.getNamedPlace(.home), home.id == departId {
            let stateEvent = SetStateEvent(id: place.id,
                                           location: CLLocationCoordinate2D(
                                            latitude: place.median[1],
                                            longitude: place.median[0]),
                                           date: departure.end,
                                           eventType: .depart,
                                           label: home.label)
            completionHandler(stateEvent)
          }
        }
      }
    })
    .addDisposableTo(disposeBag)
  }
}
