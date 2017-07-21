import Foundation
import RxSwift

extension ObservableType where Self.E == SketchUpdate<Transition> {
  func getLatest(current currentLatest: (Transition, (Cluster, Cluster))?, places placesSketch: Clusters) -> Observable<(Transition, (Cluster, Cluster))?> {
    return self
      .flatMap { update -> Observable<(Transition, (Cluster, Cluster))?> in
        var transition: Transition? = nil
        if let added = update.added.first,let currentLatest = currentLatest, added.lastObserved >= currentLatest.0.lastObserved {
          transition = added
        // if a single step can merge multiple places, should the following be updated?
        // i can't tell yet...
        } else if let merged = update.merged.first,
          let currentLatest = currentLatest,
          (currentLatest.0.id == merged.updated.id || currentLatest.0.id == merged.removed.id) {
          transition = merged.updated
        }

        guard
          let latest = transition,
          let leftPlace = placesSketch.find(byId: latest.leftId),
          let rightPlace = placesSketch.find(byId: latest.rightId)
          else { return Observable.empty() }

        return Observable.of((latest, (leftPlace, rightPlace)))
      }
  }
}
