import Foundation
import CoreLocation

public extension SetSDK {

  public enum PlaceType {
    case home
//    case work
  }

  public func onArrival(to: PlaceType, completionHandler: @escaping (SetTransitionState) -> Void) {
    self.checkOutIn.arrivals.subscribe(onNext: { [weak self] arrival in
//      print("arrival", arrival.start)
      completionHandler(arrival)
    })
  }

  public func onDeparture(from: PlaceType, completionHandler: @escaping (SetTransitionState) -> Void) {
    self.checkOutIn.departures.subscribe(onNext: { [weak self] departure in
//      print("departure", departure.end)
      completionHandler(departure)
    })
  }
}
