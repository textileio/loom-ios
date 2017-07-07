import Foundation
import CoreLocation

public extension SetSDK {
  internal func getPlaceLabel(fromPlaceId id: String) -> String? {
    return SetSDK.instance.placesSketch.find(byId: id)?.label
  }

  internal func getNamedPlace(type: SetPlaceType) -> [SetPlace] {
    switch(type) {
    case(.home):
      return SetSDK.instance.placesSketch.find(byLabel: "home").map {
        SetPlace(id: $0.id,
                 location: CLLocationCoordinate2D(latitude: $0.median[1],
                                                  longitude: $0.median[0]),
                 label: $0.label)
      }
    case(.work):
      return SetSDK.instance.placesSketch.find(byLabel: "work").map {
        SetPlace(id: $0.id,
                 location: CLLocationCoordinate2D(latitude: $0.median[1],
                                                  longitude: $0.median[0]),
                 label: $0.label)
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
