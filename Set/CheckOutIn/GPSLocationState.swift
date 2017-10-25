import Foundation
import CoreLocation

internal struct GPSTripSummary: CustomStringConvertible, TripSummarizable {
  let previousDwell: GPSDwellSummary?
  let beginTimestamp: Date
  let beginPlace: Cluster
  let endTimestamp: Date
  let endPlace: Cluster
  let route: [GPSPoint]
  let distance: CLLocationDistance
  let primaryMode: ActivityType

  var tripDuration: TimeInterval {
    return endTimestamp.timeIntervalSince(beginTimestamp)
  }

  var description: String {
    return "start: \(Globals.dateFormatter.string(from: beginTimestamp)), duration: \(Globals.durationFormatter.string(from: tripDuration)!), distance: \(distance), mode: \(primaryMode.description)"
  }

  var summary: TripSummary {
    return TripSummary(leftId: beginPlace.id, dwellDuration: previousDwell?.duration, dwellEndTimestamp: previousDwell?.endTimestamp, dwellBeginTimestamp: previousDwell?.beginTimestamp, rightId: endPlace.id, rightStart: endTimestamp, tripDuration: tripDuration)
  }
}

internal struct GPSDwellSummary: CustomStringConvertible, DwellSummarizable {
  let beginTimestamp: Date
  let place: Cluster
  let endTimestamp: Date

  var duration: TimeInterval {
    return endTimestamp.timeIntervalSince(beginTimestamp)
  }

  var description: String {
    return "start: \(Globals.dateFormatter.string(from: beginTimestamp)), duration: \(Globals.durationFormatter.string(from: duration)!)"
  }

  var summary: DwellSummary {
    return DwellSummary(beginTimestamp: beginTimestamp, placeId: place.id, endTimestamp: endTimestamp, duration: duration)
  }
}

internal final class GPSLocationState {

  // TODO: Should there be a max limit on trip durtation/dwell time?
  // Issue #173

  enum State {
    case place(cluster: Cluster, begin: Date, tripSummary: GPSTripSummary?)
    case trip(begin: Date, from: Cluster, dwellSummary: GPSDwellSummary?)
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
        return now.timeIntervalSince(begin)
      case .trip(let begin, _, _):
        return now.timeIntervalSince(begin)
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

  private(set) var currentState: State = .unknown
  private(set) var completedTrip: GPSTripSummary?
  private(set) var completedDwell: GPSDwellSummary?

  let tripMonitor: GPSTripMonitor

  init(state: State, routeProvider: GPSRouteManager, activityRecordProvider: ActivityRecordsProvider, tripRoute: [GPSPoint] = [], tripActivities: [ActivityRecord] = []) {
    self.currentState = state
    self.tripMonitor = GPSTripMonitor(routeProvider: routeProvider, activityRecordProvider: activityRecordProvider)
    if case .trip = currentState {
      tripMonitor.start(withRoute: tripRoute, withActivities: tripActivities)
    }
  }

  func update(withEvent event: GPSVisitEvent, onPlace place: Cluster) {
    switch event.action {
    case .arrive(let arrivalTime):
      defer {
        tripMonitor.stop()
      }
      // If were were already at a place and it is the same as the new arrival, ignore the new arrival
      if case .place(let existingPlace, _, _) = currentState, existingPlace.id == place.id {
        return
      }

      SetSDK.instance.notifier.displayNotification(title: "Arrived", body: place.id)

      // Check if we were on a trip and create a transition if so
      var tripSummary: GPSTripSummary?
      if case .trip(let begin, let beginPlace, let dwellSummary) = currentState {

        // Create new trip summary
        tripSummary = GPSTripSummary(
          previousDwell: dwellSummary,
          beginTimestamp: begin,
          beginPlace: beginPlace,
          endTimestamp: arrivalTime,
          endPlace: place,
          route: tripMonitor.route,
          distance: tripMonitor.distance,
          primaryMode: tripMonitor.pimaryMode
        )

        // Update current trip summary
        completedTrip = tripSummary

        SetSDK.instance.notifier.displayNotification(title: "Trip Summary", body: tripSummary!.description)
      }
      currentState = .place(cluster: place, begin: arrivalTime, tripSummary: tripSummary)
    case .depart(_, let departureTime):
      // If we somehow get another departure for a trip we're already on, ignore the new departure
      if case .trip(_, let existingPlace, _) = currentState, existingPlace.id == place.id {
        return
      }

      SetSDK.instance.notifier.displayNotification(title: "Departed", body: place.id)

      // If we were dwelling and our departure is from the same place as we were dwelling, create a dwell summary
      var dwellSummary: GPSDwellSummary?
      if case .place(let dwellingPlace, let begin, _) = currentState, dwellingPlace.id == place.id {
        dwellSummary = GPSDwellSummary(
          beginTimestamp: begin,
          place: dwellingPlace,
          endTimestamp: departureTime
        )
        completedDwell = dwellSummary
        SetSDK.instance.notifier.displayNotification(title: "Dwell Summary", body: dwellSummary!.description)
      }
      let coord = CLLocationCoordinate2D(latitude: place.median[1], longitude: place.median[0])
      let location = CLLocation(coordinate: coord, altitude: 0, horizontalAccuracy: event.horizontalAccuracy, verticalAccuracy: 0, timestamp: departureTime)
      currentState = .trip(begin: departureTime, from: place, dwellSummary: dwellSummary)

      tripMonitor.stop()
      tripMonitor.start(withPoint: GPSPoint(type: .trip, location: location))
    }
  }

  // We'll leave the completed trip and dwell states alone for now. Anyone interested in
  // that data has already consumed it by now, and should handle cluster removals and merges on their own.

  // TODO: Verify that Cluster being a reference type guarantees that updates to a Cluster upstream are visible
  // in our references to the same cluster here.
  // Issue #174

  func handleMerge(merged: SketchUpdate<Cluster>.MergedItems) {
    if case .place(let currentPlace, let currentBegin, let currentTripSummary) = currentState,
       currentPlace.id == merged.removed.id {
      currentState = .place(cluster: merged.updated, begin: currentBegin, tripSummary: currentTripSummary)
    } else if case .trip(let begin, let from, let dwellSummary) = currentState,
              from.id == merged.removed.id {
      currentState = .trip(begin: begin, from: merged.updated, dwellSummary: dwellSummary)
    }
  }

  func handleRemove(place: Cluster) {
    if case .place(let currentPlace, _, _) = currentState, currentPlace.id == place.id {
      currentState = .unknown
    } else if case .trip(_, let from, _) = currentState, from.id == place.id {
      currentState = .unknown
    }
  }

  func arrivalVia(wifiRecord: WifiRecord, toPlace place: Cluster) -> GPSVisitEvent {
    return GPSVisitEvent(action: .arrive(time: wifiRecord.recordDate),
                         coordinate: CLLocationCoordinate2DMake(place.median[1], place.median[0]),
                         horizontalAccuracy: 10)
  }
}
