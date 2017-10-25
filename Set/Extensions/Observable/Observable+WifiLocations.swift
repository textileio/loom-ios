//import Foundation

//<<<<<<< HEAD
//extension ObservableType where Self.E == WifiRecord {
//  func updateSketch(wifiLocations: WifiLocations) -> Observable<SketchUpdate<WifiLocation>> {
//    return self
//      .flatMap { wifiRecord -> Observable<SketchUpdate<WifiLocation>> in
//        return Observable.from(optional: wifiLocations.add(record: wifiRecord))
//    }
//  }
//}
//
//// MARK: - Handles the input of a new Cluster when Wifi is connected, to update wifiLocations with clusterId
//extension ObservableType where Self.E == (clusterId: String, wifi: WifiRecord) {
//  func updateSketch(wifiLocations: WifiLocations) -> Observable<SketchUpdate<WifiLocation>> {
//    return self
//      .flatMap { data -> Observable<SketchUpdate<WifiLocation>> in
//        return Observable.from(wifiLocations.add(clusterId: data.clusterId, wifi: data.wifi))
//    }
//  }
//}
//=======
//extension ObservableType where Self.E == (WifiRecord, String?) {
//  func updateSketch(wifiLocations wifiLocationsSketch: WifiLocations) -> Observable<SketchUpdate<WifiLocation>> {
//    return self
//      .flatMap { (wifiRecord, clusterId) -> Observable<SketchUpdate<WifiLocation>> in
//        return Observable.from(optional: wifiLocationsSketch.add(wifiRecord, clusterId: clusterId))
//    }
//  }
//}
//>>>>>>> wip

//extension ObservableType where Self.E == (WifiRecord, WifiRecord) {
//  func updatePairs(wifiLocations wifiLocationsSketch: WifiLocations) -> Observable<SketchUpdate<WifiLocation>> {
//    return self
//      .flatMap { (first, second) -> Observable<SketchUpdate<WifiLocation>> in
//        return Observable.from(optional: wifiLocationsSketch.pair(first: first, second: second))
//    }
//  }
//}

//extension ObservableType where Self.E == SketchUpdate<Cluster> {
//  func syncMerges(to wifiLocationsSketch: WifiLocations) -> Observable<SketchUpdate<WifiLocation>> {
//    return self
//      .flatMap { placesSketchUpdate -> Observable<SketchUpdate<WifiLocation>> in
//        let placesTransitionLog = placesSketchUpdate.merged.map { merge -> SketchUpdate<WifiLocation> in
//          return wifiLocationsSketch.merge(merge.updated.id, withId: merge.removed.id)
//        }
//        return Observable.from(placesTransitionLog)
//    }
//  }

//  func syncRemovals(to wifiLocationsSketch: WifiLocations) -> Observable<SketchUpdate<WifiLocation>> {
//    return self
//      .flatMap { placesSketchUpdate -> Observable<SketchUpdate<WifiLocation>> in
//        let removals = placesSketchUpdate.removed.map { removed -> SketchUpdate<WifiLocation> in
//          return wifiLocationsSketch.remove(byAssociation: removed.id)
//        }
//        return Observable.from(removals)
//    }
//  }
//}
