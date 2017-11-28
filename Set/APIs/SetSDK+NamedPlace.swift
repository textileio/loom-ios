import Foundation
import CoreLocation

public extension SetSDK {

  internal func getPlaceLabel(fromPlaceId id: String) -> String? {
    guard SetSDK.instance.state == .running else { return nil }
    // TODO: We should manage an array not a singleton down the road
    return SetSDK.instance.labelsSketch.find(byAssociation: id).first?.text
  }

  internal func getNamedPlace(type: PlaceType) -> [Place] {
    guard SetSDK.instance.state == .running else { return [] }
    let set = SetSDK.instance
    switch type {
    case .home:
      return set.labelsSketch.associationsAndTypes(byText: "home").map { found in
        var location: CLLocationCoordinate2D?
        if found.type == Cluster.self, let place = set.clustersSketch.find(byId: found.label.association) {
          location = CLLocationCoordinate2D(latitude: place.median[1],
                                            longitude: place.median[0])
        }
        return Place(id: found.label.association,
                     location: location,
                     labels: [found.label.text])
      }
    case .work:
      return set.labelsSketch.associationsAndTypes(byText: "work").map { found in
        var location: CLLocationCoordinate2D?
        if found.type == Cluster.self, let place = set.clustersSketch.find(byId: found.label.association) {
          location = CLLocationCoordinate2D(latitude: place.median[1],
                                            longitude: place.median[0])
        }
        return Place(id: found.label.association,
                     location: location,
                     labels: [found.label.text])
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
