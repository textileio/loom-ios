import Foundation
import RxSwift
import CoreLocation

extension ObservableType where Self.E == SetPoint {
  func updateSketch(places placesSketch: Clusters) -> Observable<SketchUpdate<Cluster>> {
    return self
      .map { point in
        return ClustersInput(
          x: point.filteredLocation.coordinate.longitude,
          y: point.filteredLocation.coordinate.latitude,
          date: point.filteredLocation.timestamp,
          errorCovariance: point.covariance
        )
      }
      .flatMap { placesInput in
        return placesSketch.add(placesInput)
      }
  }
}

extension ObservableType where Self.E == VisitsEvent {
  func updateSketch(places placesSketch: Clusters) -> Observable<SketchUpdate<Cluster>> {
    return self
      .map { event in
        return ClustersInput(
          x: event.coordinate.longitude,
          y: event.coordinate.latitude,
          date: event.primaryTimestamp
        )
      }
      .flatMap { clustersInput in
        return placesSketch.add(clustersInput)
    }
  }
}
