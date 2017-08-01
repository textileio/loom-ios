import Foundation
import RxSwift
import CoreLocation

struct TripSummary: CustomStringConvertible {
  let previousDwell: DwellSummary?
  let beginTimestamp: Date
  let beginPlace: Cluster
  let endTimestamp: Date
  let endPlace: Cluster
  let route: [CLLocation]
  let distance: CLLocationDistance
  let primaryMode: SetActivityType

  var tripDuration: TimeInterval {
    return endTimestamp.timeIntervalSince(beginTimestamp)
  }

  var description: String {
    return "start: \(Globals.dateFormatter.string(from: beginTimestamp)), duration: \(Globals.durationFormatter.string(from: tripDuration)!), distance: \(distance), mode: \(primaryMode.description)"
  }
}

struct DwellSummary: CustomStringConvertible {
  let beginTimestamp: Date
  let place: Cluster
  let endTimestamp: Date
  var duration: TimeInterval {
    return endTimestamp.timeIntervalSince(beginTimestamp)
  }

  var description: String {
    return "start: \(Globals.dateFormatter.string(from: beginTimestamp)), duration: \(Globals.durationFormatter.string(from: duration)!)"
  }
}

class LocationState {

  // TODO: Should there be a max limit on trip durtation/dwell time?

  enum State {
    case place(cluster: Cluster, begin: Date)
    case trip(begin: Date, from: Cluster, dwellSummary: DwellSummary?, tripMonitor: TripMonitor)
    case unknown

    var begin: Date? {
      switch self {
      case .place(_, let begin):
        return begin
      case .trip(let begin, _, _, _):
        return begin
      case .unknown:
        return nil
      }
    }

    var duration: TimeInterval {
      switch self {
      case .place(_, let begin):
        return Date().timeIntervalSince(begin)
      case .trip(let begin, _, _, _):
        return Date().timeIntervalSince(begin)
      case .unknown:
        return 0
      }
    }

    var associatedCluster: Cluster? {
      switch self {
      case .place(let cluster, _):
        return cluster
      case .trip(_, let from, _, _):
        return from
      case .unknown:
        return nil
      }
    }
  }

  let currentState: Variable<State> = Variable(.unknown)
  let completedTrip: Variable<TripSummary?> = Variable(nil)
  let completedDwell: Variable<DwellSummary?> = Variable(nil)

  private let tripMonitor: TripMonitor

  lazy private(set) var completedTrips: Observable<TripSummary> = self.completedTrip
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }

  lazy private(set) var completedDwells: Observable<DwellSummary> = self.completedDwell
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }

  init(persistedtState: State, configuration: Configuration) {
    self.currentState.value = persistedtState
    if case .trip(_, _, _, let tripMonitor) = currentState.value {
      self.tripMonitor = tripMonitor
    } else {
      tripMonitor = TripMonitor(
        routeProvider: configuration.routeProvider,
        activityRecordProvider: configuration.activityRecordProvider
      )
    }
  }

  func update(withEvent event: VisitsEvent, onPlace place: Cluster) {
    switch event.action {
    case .arrive:
      defer {
        tripMonitor.stop()
      }
      // If were were already at a place and it is the same as the new arrival, ignore the new arrival
      if case .place(let existingPlace, _) = currentState.value, existingPlace.id == place.id {
        return
      }

      SetSDK.instance.notifier.displayNotification(title: "Arrived", body: place.label ?? place.id)

      // Check if we were on a trip and create a transition if so
      if case .trip(let begin, let beginPlace, let dwellSummary, let tripMonitor) = currentState.value {
        let summary = TripSummary(
          previousDwell: dwellSummary,
          beginTimestamp: begin,
          beginPlace: beginPlace,
          endTimestamp: event.primaryTimestamp,
          endPlace: place,
          route: tripMonitor.route,
          distance: tripMonitor.distance,
          primaryMode: tripMonitor.pimaryMode
        )
        completedTrip.value = summary
        SetSDK.instance.notifier.displayNotification(title: "Trip Summary", body: summary.description)
      }
      currentState.value = .place(cluster: place, begin: event.primaryTimestamp)
    case .depart:
      // If we somehow get another departure for a trip we're already on, ignore the new departure
      if case .trip(_, let existingPlace, _, _) = currentState.value, existingPlace.id == place.id {
        return
      }

      SetSDK.instance.notifier.displayNotification(title: "Departed", body: place.label ?? place.id)

      // If we were dwelling and our departure is from the same place as we were dwelling, create a dwell summary
      if case .place(let dwellingPlace, let begin) = currentState.value, dwellingPlace.id == place.id {
        let summary = DwellSummary(
          beginTimestamp: begin,
          place: dwellingPlace,
          endTimestamp: event.primaryTimestamp
        )
        completedDwell.value = summary
        SetSDK.instance.notifier.displayNotification(title: "Dwell Summary", body: summary.description)
      } else {
        completedDwell.value = nil
      }
      let coord = CLLocationCoordinate2D(latitude: place.median[1], longitude: place.median[0])
      let location = CLLocation(coordinate: coord, altitude: 0, horizontalAccuracy: event.horizontalAccuray, verticalAccuracy: 0, timestamp: event.primaryTimestamp)
      currentState.value = .trip(begin: event.primaryTimestamp, from: place, dwellSummary: completedDwell.value, tripMonitor: tripMonitor)
      tripMonitor.start(fromRoute: [location])
    }
  }

  // We'll leave the completed trip and well states alone for now. Anyone interested in
  // that data has already consumed it by now, and should handle cluster removals and merges on their own.

  // TODO: Verify that Cluster being a reference type guarantees that updates to a Cluster upstream are visible
  // in our references to the same cluster here.

  func handleMerge(_ merged: SketchUpdate<Cluster>.MergedItems) {
    if case .place(let currentPlace, let currentBegin) = currentState.value, currentPlace.id == merged.removed.id {
      currentState.value = .place(cluster: merged.updated, begin: currentBegin)
    } else if case .trip(let begin, let from, let dwellSummary, let monitor) = currentState.value, from.id == merged.removed.id {
      currentState.value = .trip(begin: begin, from: merged.updated, dwellSummary: dwellSummary, tripMonitor: monitor)
    }
  }

  func handleRemove(place: Cluster) {
    if case .place(let currentPlace, _) = currentState.value, currentPlace.id == place.id {
      currentState.value = .unknown
    } else if case .trip(_, let from, _, _) = currentState.value, from.id == place.id {
      currentState.value = .unknown
    }
  }

}
