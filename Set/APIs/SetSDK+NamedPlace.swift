import Foundation
import CoreLocation

public extension SetSDK {
  internal func getNamedPlace(_ placeType: SetPlaceType) -> SetPlace? {

    print("function \(#function)")

    switch(placeType){
    case(.home):
      if let home = self.namedPlaces.filter({ $0.place.label == "Home" }).first {
        if Date().timeIntervalSince(home.lastUpdate ) < 24.0 * 60 * 60 {
          return home.place
        } else {
          self.namedPlaces = self.namedPlaces.filter{ $0.place.label != "Home" }
        }
      }
      // check if it is too soon to start guessing
      if SetSDK.instance.placesSketch.places.count <= 6 { return nil }
      let calendar = Calendar.current
      let today = Date()
      var places = SetSDK.instance.placesSketch.places.sorted(by: { $0.mass > $1.mass })
      print("places \(#function)")
      let maxMass = places.first?.mass ?? 0.0
      places = places.filter{ $0.mass >= maxMass / 5.0 }
      print("filter \(#function)")
      let home = places
        .flatMap{ place -> (Place, Double)? in
          guard let occ = SetSDK.instance.occurrencesSketch.find(byAssociation: place.id) else { return nil }
          let varience = occ.variance ?? 0.0
          let massRatio = place.mass / maxMass
          let days = calendar.dateComponents([.day], from: place.lastUpdate, to: today).day!
          let decay = 1.0 - 0.03 * Double(days) // in 30 days home will have decayed
          let transitions = SetSDK.instance.transitionsSketch.visitationCountTo(rightId: place.id)
          return (place, massRatio * varience * Double(transitions) * decay)
        }
        .sorted(by: { $0.1 > $1.1 })
        .first
      if let home = home {
        let homePlace = SetPlace(id: home.0.id,
                        location: CLLocationCoordinate2D(latitude: home.0.median[1],
                                                         longitude: home.0.median[0]),
                        label: "Home")
        self.namedPlaces.append((place: homePlace, lastUpdate: Date()))
        return homePlace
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
