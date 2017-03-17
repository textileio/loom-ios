import Foundation
import CoreLocation
import Sketches

public extension SetSDK {
  public func getHome() -> SetPlace? {
    // check if it is too soon to start guessing
    if SetSDK.instance.placesSketch.places.count <= 6 { return nil }
    let places = SetSDK.instance.placesSketch.trim(byMassRatio: 0.0).sorted(by: { $0.mass > $1.mass })
    let home = places
      .filter{ $0.mass > 1000 }
      .flatMap{ place -> (Place, Double)? in
        guard let varience = SetSDK.instance.occurrencesSketch.find(byAssociation: place.id)?.variance else { return nil }
        let t = Calendar.current.dateComponents([.day], from: place.lastUpdate, to: Date()).day!
        let decay = 1.0 - 0.005 * Double(t) // in 200 days home will have decayed
        let transitions = SetSDK.instance.transitionsSketch.visitationCountTo(rightId: place.id) +
                          SetSDK.instance.transitionsSketch.visitationCountFrom(leftId: place.id)
        return (place, varience * Double(transitions) * decay)
      }
      .sorted(by: { $0.1 > $1.1 })
      .first
    if let home = home {
      return SetPlace(id: home.0.id,
                      location: CLLocationCoordinate2D(latitude: home.0.median[1],
                                                       longitude: home.0.median[0]),
                      label: "Home")
    }
    return nil
  }

  private func getAddress(withCoordinates coordinates: CLLocationCoordinate2D, completionHandler: @escaping ((CLPlacemark?, Error?)->())) {
    let lat: CLLocationDegrees = coordinates.latitude
    let lon: CLLocationDegrees = coordinates.longitude
    let rawLocation: CLLocation =  CLLocation(latitude: lat, longitude: lon)
    CLGeocoder().reverseGeocodeLocation(rawLocation, completionHandler: {(placemarks, error) -> Void in
      var placemark: CLPlacemark? = nil
      if let pm: CLPlacemark = placemarks?[0] {
        placemark = pm
      }
      completionHandler(placemark, error)
    })
  }
}
