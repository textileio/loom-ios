import Foundation
import RxSwift

extension ObservableType where Self.E == (WifiRecord, String?) {
  func updateSketch(wifiLocations wifiLocationsSketch: WifiLocations) -> Observable<SketchUpdate<WifiLocation>> {
    return self
      .flatMap { (wifiRecord, clusterId) -> Observable<SketchUpdate<WifiLocation>> in
        return Observable.from(optional: wifiLocationsSketch.add(wifiRecord, clusterId: clusterId))
    }
  }
}

extension ObservableType where Self.E == (WifiRecord, WifiRecord) {
  func updatePairs(wifiLocations wifiLocationsSketch: WifiLocations) -> Observable<SketchUpdate<WifiLocation>> {
    return self
      .flatMap { (first, second) -> Observable<SketchUpdate<WifiLocation>> in
        return Observable.from(optional: wifiLocationsSketch.pair(first: first, second: second))
    }
  }
}

extension ObservableType where Self.E == SketchUpdate<Cluster> {
  func syncMerges(to wifiLocationsSketch: WifiLocations) -> Observable<SketchUpdate<WifiLocation>> {
    return self
      .flatMap { placesSketchUpdate -> Observable<SketchUpdate<WifiLocation>> in
        let placesTransitionLog = placesSketchUpdate.merged.map { merge -> SketchUpdate<WifiLocation> in
          return wifiLocationsSketch.merge(merge.updated.id, withId: merge.removed.id)
        }
        return Observable.from(placesTransitionLog)
    }
  }

  func syncRemovals(to wifiLocationsSketch: WifiLocations) -> Observable<SketchUpdate<WifiLocation>> {
    return self
      .flatMap { placesSketchUpdate -> Observable<SketchUpdate<WifiLocation>> in
        let removals = placesSketchUpdate.removed.map { removed -> SketchUpdate<WifiLocation> in
          return wifiLocationsSketch.remove(byAssociation: removed.id)
        }
        return Observable.from(removals)
    }
  }
}
