import Foundation
import RxSwift
import CoreLocation
import Sketches

extension ObservableType where Self.E == CLLocation {
  func updateSketch(places placesSketch: Places) -> Observable<SketchUpdate<Place>> {
    return self
      .map { location in
        return PlacesInput(
          x: location.coordinate.longitude,
          y: location.coordinate.latitude,
          date: location.timestamp
        )
      }
      .flatMap { placesInput in
        return placesSketch.add(placesInput)
      }
      .shareReplay(0)
  }
}
