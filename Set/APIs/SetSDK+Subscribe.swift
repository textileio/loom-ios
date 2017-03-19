import Foundation
import CoreLocation

public extension SetSDK {

  public enum PlaceType {
    case home
    case any
//    case work
  }

  public func onArrival(to: PlaceType, completionHandler: @escaping (SetTransitionState) -> Void) {
    self.checkOutIn.arrivals.subscribe(onNext: { [weak self] arrival in
      switch(to) {
      case(.any):
        completionHandler(arrival)
      case(.home):
        if let home = self?.getNamedPlace(.home), home.id == arrival.id {
          completionHandler(arrival)
        }
      }
    })
  }

  public func onDeparture(from: PlaceType, completionHandler: @escaping (SetTransitionState) -> Void) {
    self.checkOutIn.departures.subscribe(onNext: { [weak self] departure in
      switch(from) {
      case(.any):
        completionHandler(departure)
      case(.home):
        if let home = self?.getNamedPlace(.home), home.id == departure.id {
          completionHandler(departure)
        }
      }
    })
  }
}
