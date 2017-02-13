import Foundation
import CoreLocation

public extension SetSDK {
  public func getHome() -> SetPlace? {
    // check if it is too soon to start guessing
    if SetSDK.instance.placesSketch.places.count <= 2 { return nil }
    let places = SetSDK.instance.placesSketch.trim(byMassRatio: 0.0).sorted(by: { $0.mass > $1.mass })
    let home = places
      .flatMap{($0, SetSDK.instance.occurrencesSketch.find(byAssociation: $0.id)?.variance)}
      .filter{$0.1 != nil} // remove any where we have no varience data
      .sorted(by: { $0.1! > $1.1! })
      .first
    if let home = home {
      return SetPlace(id: home.0.id,
                      location: CLLocationCoordinate2D(latitude: home.0.median[1],
                                                       longitude: home.0.median[0]),
                      label: "Home")
    }
    return nil
  }
}
