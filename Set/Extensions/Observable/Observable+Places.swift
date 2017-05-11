import Foundation
import RxSwift
import CoreLocation

extension ObservableType where Self.E == SetPoint {
  func updateSketch(places placesSketch: Places) -> Observable<SketchUpdate<Place>> {
    return self
      .map { point in
        return PlacesInput(
          x: point.filteredLocation.coordinate.longitude,
          y: point.filteredLocation.coordinate.latitude,
          date: point.filteredLocation.timestamp,
          errorCovariance: point.covariance
        )
      }
      .flatMap { placesInput in
        return placesSketch.add(placesInput)
      }
      .shareReplay(0)
  }
}
