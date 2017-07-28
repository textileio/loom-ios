import Foundation
import CoreLocation

public extension SetSDK {

  internal func getPlaceLabel(fromPlaceId id: String) -> String? {
    return SetSDK.instance.placesSketch.find(byId: id)?.label
  }

  internal func getNamedPlace(type: PlaceType) -> [Place] {
    switch type {
    case .home:
      return SetSDK.instance.placesSketch.find(byLabel: "home").map { setplace in
        return Place(id: setplace.id,
              location: CLLocationCoordinate2D(latitude: setplace.median[1],
                                               longitude: setplace.median[0]),
              label: setplace.label)
      }
    case .work:
      return SetSDK.instance.placesSketch.find(byLabel: "work").map { setplace in
        return Place(id: setplace.id,
              location: CLLocationCoordinate2D(latitude: setplace.median[1],
                                               longitude: setplace.median[0]),
              label: setplace.label)
      }
    default:
      return []
    }
  }

  private func getAddress(withCoordinates coordinates: CLLocationCoordinate2D, completionHandler: @escaping (CLPlacemark?, Error?) -> Void) {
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
