import Foundation
import CoreLocation
import Sketches

public extension SetSDK {
  public func getNamedPlace(_ placeType: PlaceType) -> SetPlace? {
    switch(placeType){
    case(.home):
      // check if it is too soon to start guessing
      if SetSDK.instance.placesSketch.places.count <= 6 { return nil }
      let calendar = Calendar.current
      let today = Date()
      let places = SetSDK.instance.placesSketch.trim(byMassRatio: 0.25).sorted(by: { $0.mass > $1.mass })
      let maxMass = places.first?.mass ?? 0.0
      let home = places
        .flatMap{ place -> (Place, Double)? in
          guard let varience = SetSDK.instance.occurrencesSketch.find(byAssociation: place.id)?.variance else { return nil }
          let massRatio = place.mass / maxMass
          let days = calendar.dateComponents([.day], from: place.lastUpdate, to: today).day!
          let decay = 1.0 - 0.03 * Double(days) // in 30 days home will have decayed
          let transitions = SetSDK.instance.transitionsSketch.visitationCountTo(rightId: place.id)
          return (place, massRatio * varience * Double(transitions) * decay)
        }
        .sorted(by: { $0.1 > $1.1 })
        .first
      if let home = home {
        return SetPlace(id: home.0.id,
                        location: CLLocationCoordinate2D(latitude: home.0.median[1],
                                                         longitude: home.0.median[0]),
                        label: "Home")
      } else {
        print("no home")
      }
      return nil
    default:
      return nil
    }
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
