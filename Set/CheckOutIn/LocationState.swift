import Foundation
import RxSwift
import CoreLocation

struct TripSummary: CustomStringConvertible {
  let previousDwell: DwellSummary?
  let beginTimestamp: Date
  let beginPlace: Cluster
  let endTimestamp: Date
  let endPlace: Cluster
  let route: [Point]
  let distance: CLLocationDistance
  let primaryMode: ActivityType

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
  // Issue #173

  enum State {
    case place(cluster: Cluster, begin: Date, tripSummary: TripSummary?)
    case trip(begin: Date, from: Cluster, dwellSummary: DwellSummary?)
    case unknown

    var begin: Date? {
      switch self {
      case .place(_, let begin, _):
        return begin
      case .trip(let begin, _, _):
        return begin
      case .unknown:
        return nil
      }
    }

    var duration: TimeInterval {
      switch self {
      case .place(_, let begin, _):
        return Date().timeIntervalSince(begin)
      case .trip(let begin, _, _):
        return Date().timeIntervalSince(begin)
      case .unknown:
        return 0
      }
    }

    var associatedCluster: Cluster? {
      switch self {
      case .place(let cluster, _, _):
        return cluster
      case .trip(_, let from, _):
        return from
      case .unknown:
        return nil
      }
    }
  }

  let currentState: Variable<State> = Variable(.unknown)
  let completedTrip: Variable<TripSummary?> = Variable(nil)
  let completedDwell: Variable<DwellSummary?> = Variable(nil)

  let tripMonitor: TripMonitor

  lazy private(set) var completedTrips: Observable<TripSummary> = self.completedTrip
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }

  lazy private(set) var completedDwells: Observable<DwellSummary> = self.completedDwell
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }

  init(state: State, configuration: Configuration, tripRoute: [Point] = [], tripActivities: [ActivityRecord] = []) {
    self.currentState.value = state
    self.tripMonitor = TripMonitor(
      routeProvider: configuration.routeProvider,
      activityRecordProvider: configuration.activityRecordProvider
    )
    if case .trip = currentState.value {
      tripMonitor.start(withRoute: tripRoute, withActivities: tripActivities)
    }
  }

  func update(withEvent event: VisitsEvent, onPlace place: Cluster) {
    switch event.action {
    case .arrive:
      defer {
        tripMonitor.stop()
      }
      // If were were already at a place and it is the same as the new arrival, ignore the new arrival
      if case .place(let existingPlace, _, _) = currentState.value, existingPlace.id == place.id {
        return
      }

      SetSDK.instance.notifier.displayNotification(title: "Arrived", body: place.label ?? place.id)

      // Check if we were on a trip and create a transition if so
      var tripSummary: TripSummary?
      if case .trip(let begin, let beginPlace, let dwellSummary) = currentState.value {

        // Mark current route points as not on route and in summary
        tripMonitor.removeOnRouteFlagAndAddInSummaryFlagToCurrentRoute()

        // Mark current activities as not on route
        tripMonitor.removeAllFlagsFromCurrentActivities()

        // Create new trip summary
        tripSummary = TripSummary(
          previousDwell: dwellSummary,
          beginTimestamp: begin,
          beginPlace: beginPlace,
          endTimestamp: event.primaryTimestamp,
          endPlace: place,
          route: tripMonitor.route,
          distance: tripMonitor.distance,
          primaryMode: tripMonitor.pimaryMode
        )

        if let lastTripSummary = completedTrip.value {
          // Mark old route points as not in summary
          tripMonitor.removeAllFlags(fromRoute: lastTripSummary.route)
        }

        // Finally, update current trip summary
        completedTrip.value = tripSummary

        SetSDK.instance.notifier.displayNotification(title: "Trip Summary", body: tripSummary!.description)
      }
      currentState.value = .place(cluster: place, begin: event.primaryTimestamp, tripSummary: tripSummary)
    case .depart:
      // If we somehow get another departure for a trip we're already on, ignore the new departure
      if case .trip(_, let existingPlace, _) = currentState.value, existingPlace.id == place.id {
        return
      }

      SetSDK.instance.notifier.displayNotification(title: "Departed", body: place.label ?? place.id)

      // If we were dwelling and our departure is from the same place as we were dwelling, create a dwell summary
      var dwellSummary: DwellSummary?
      if case .place(let dwellingPlace, let begin, _) = currentState.value, dwellingPlace.id == place.id {
        dwellSummary = DwellSummary(
          beginTimestamp: begin,
          place: dwellingPlace,
          endTimestamp: event.primaryTimestamp
        )
        completedDwell.value = dwellSummary
        SetSDK.instance.notifier.displayNotification(title: "Dwell Summary", body: dwellSummary!.description)
      }
      let coord = CLLocationCoordinate2D(latitude: place.median[1], longitude: place.median[0])
      let location = CLLocation(coordinate: coord, altitude: 0, horizontalAccuracy: event.horizontalAccuray, verticalAccuracy: 0, timestamp: event.primaryTimestamp)
      currentState.value = .trip(begin: event.primaryTimestamp, from: place, dwellSummary: dwellSummary)

      // Clear existing trip data just to be safe
      tripMonitor.removeAllFlagsFromCurrentRoute()
      tripMonitor.removeAllFlagsFromCurrentActivities()
      tripMonitor.stop()

      tripMonitor.start(withPoint: Point(type: .trip, location: location))
    }
  }

  // We'll leave the completed trip and dwell states alone for now. Anyone interested in
  // that data has already consumed it by now, and should handle cluster removals and merges on their own.

  // TODO: Verify that Cluster being a reference type guarantees that updates to a Cluster upstream are visible
  // in our references to the same cluster here.
  // Issue #174

  func handleMerge(_ merged: SketchUpdate<Cluster>.MergedItems) {
    if case .place(let currentPlace, let currentBegin, let currentTripSummary) = currentState.value, currentPlace.id == merged.removed.id {
      currentState.value = .place(cluster: merged.updated, begin: currentBegin, tripSummary: currentTripSummary)
    } else if case .trip(let begin, let from, let dwellSummary) = currentState.value, from.id == merged.removed.id {
      currentState.value = .trip(begin: begin, from: merged.updated, dwellSummary: dwellSummary)
    }
  }

  func handleRemove(place: Cluster) {
    if case .place(let currentPlace, _, _) = currentState.value, currentPlace.id == place.id {
      currentState.value = .unknown
    } else if case .trip(_, let from, _) = currentState.value, from.id == place.id {
      currentState.value = .unknown
    }
  }
}

extension LocationState {

  func convertEventType(event: WifiVisitsEvent, place: Cluster) -> VisitsEvent {
    let visitEvent = VisitsEvent.init(
      action: event.action,
      coordinate: CLLocationCoordinate2D(latitude: place.median[1], longitude: place.median[0]),
      horizontalAccuray: 0
    )
    return visitEvent
  }

  func update(withWifiEvent event: WifiVisitsEvent, onPlace place: Cluster) {
//    print("Wifi Event", event.ssid)
    print(event.action.description, event.bssid)
    SetSDK.instance.notifier.displayNotification(title: "Wifi Event", body: event.ssid)
    self.update(withEvent: convertEventType(event: event, place: place), onPlace: place)
  }

//  func update(withEvent event: WifiVisitsEvent){
//    let place = Cluster(center: [0.1, 0.3], createdAt: Date(), lastUpdate: Date(), id: event.bssid)
//    place.predictedParent = event.bssid
//    print(event.action.description, event.bssid)
//  }
}
