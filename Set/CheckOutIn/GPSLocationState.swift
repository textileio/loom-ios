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

  let realmMapper: RealmMapper?
  let currentState: Variable<State> = Variable(.unknown)
  private(set) var completedTrip: GPSTripSummary?
  private(set) var completedDwell: GPSDwellSummary?

  let tripMonitor: GPSTripMonitor

  init(realmMapper: RealmMapper? = nil, routeProvider: GPSRouteManager) {
    self.realmMapper = realmMapper

    // TODO: Load these from trip state in new world
    let tripRoute: [GPSPoint] = []
    let tripActivities: [ActivityRecord] = []

    if let realmMapper = realmMapper {
      let state = realmMapper.realm.object(ofType: RealmState.self, forPrimaryKey: RealmState.keyValue)
        .flatMap({ GPSLocationState.State(persisted: $0) })
      currentState.value = state ?? .unknown
    } else {
      currentState.value = .unknown
    }

    switch currentState.value {
    case .place(_, _, let tripSummary):
      completedTrip = tripSummary
    case .trip(_, _, let dwellSummary):
      completedDwell = dwellSummary
    case .unknown:
      break
    }
    tripMonitor = GPSTripMonitor(routeProvider: routeProvider)
    if case .trip = currentState.value {
      tripMonitor.start(withRoute: tripRoute, withActivities: tripActivities)
    }
  }

  func update(withEvent event: GPSVisitEvent, cluster: Cluster) {
    switch event.action {
    case .arrive(let arrivalTime):
      defer {
        tripMonitor.stop()
      }
      // If were were already at a place and it is the same as the new arrival, ignore the new arrival
      if case .place(let existingPlace, _, _) = currentState.value, existingPlace.id == cluster.id {
        return
      }

      // Clear last completed trip
      completedDwell = nil

      SetSDK.instance.notifier.displayNotification(title: "Arrived", body: cluster.id)

      // Check if we were on a trip and create a transition if so
      var tripSummary: GPSTripSummary?
      if case .trip(let begin, let beginPlace, let dwellSummary) = currentState.value {

        // Create new trip summary
        tripSummary = GPSTripSummary(
          previousDwell: dwellSummary,
          beginTimestamp: begin,
          beginPlace: beginPlace,
          endTimestamp: arrivalTime,
          endPlace: cluster,
          route: tripMonitor.route,
          distance: tripMonitor.distance,
          primaryMode: ActivityType.pimaryMode(activities: tripMonitor.activities)
        )
        SetSDK.instance.notifier.displayNotification(title: "Trip Summary", body: tripSummary!.description)

        // Save trip summary
        completedTrip = tripSummary
      }
      currentState.value = .place(cluster: cluster, begin: arrivalTime, tripSummary: tripSummary)

      if let realmMapper = realmMapper {
        realmMapper.write(currentState.value)
      }

    case .depart(_, let departureTime):
      // If we somehow get another departure for a trip we're already on, ignore the new departure
      if case .trip(_, let existingPlace, _) = currentState.value, existingPlace.id == cluster.id {
        return
      }

      // Clear last completed trip
      completedTrip = nil

      SetSDK.instance.notifier.displayNotification(title: "Departed", body: cluster.id)

      // If we were dwelling and our departure is from the same place as we were dwelling, create a dwell summary
      var dwellSummary: GPSDwellSummary?
      if case .place(let dwellingPlace, let begin, _) = currentState.value, dwellingPlace.id == cluster.id {
        dwellSummary = GPSDwellSummary(
          beginTimestamp: begin,
          place: dwellingPlace,
          endTimestamp: departureTime
        )
        completedDwell = dwellSummary
        SetSDK.instance.notifier.displayNotification(title: "Dwell Summary", body: dwellSummary!.description)
      }
      let coord = CLLocationCoordinate2D(latitude: cluster.median[1], longitude: cluster.median[0])
      let location = CLLocation(coordinate: coord, altitude: 0, horizontalAccuracy: event.horizontalAccuracy, verticalAccuracy: 0, timestamp: departureTime)
      currentState.value = .trip(begin: departureTime, from: cluster, dwellSummary: dwellSummary)

      if let realmMapper = realmMapper {
        realmMapper.write(currentState.value)
      }

      tripMonitor.stop()
      tripMonitor.start(withPoint: GPSPoint(location: location))
    }
  }

  // We'll leave the completed trip and dwell states alone for now. Anyone interested in
  // that data has already consumed it by now, and should handle cluster removals and merges on their own.

  // TODO: Verify that Cluster being a reference type guarantees that updates to a Cluster upstream are visible
  // in our references to the same cluster here.
  // Issue #174

  func handleMerge(merged: SketchUpdate<Cluster>.MergedItems) {
    if case .place(let currentPlace, let currentBegin, let currentTripSummary) = currentState.value,
       currentPlace.id == merged.removed.id {
      currentState.value = .place(cluster: merged.updated, begin: currentBegin, tripSummary: currentTripSummary)

      if let realmMapper = realmMapper {
        realmMapper.write(currentState.value)
      }

    } else if case .trip(let begin, let from, let dwellSummary) = currentState.value,
              from.id == merged.removed.id {
      currentState.value = .trip(begin: begin, from: merged.updated, dwellSummary: dwellSummary)

      if let realmMapper = realmMapper {
        realmMapper.write(currentState.value)
      }
    }
  }

  func handleRemove(place: Cluster) {
    if case .place(let currentPlace, _, _) = currentState.value, currentPlace.id == place.id {
      currentState.value = .unknown

      if let realmMapper = realmMapper {
        realmMapper.write(currentState.value)
      }

    } else if case .trip(_, let from, _) = currentState.value, from.id == place.id {
      currentState.value = .unknown

      if let realmMapper = realmMapper {
        realmMapper.write(currentState.value)
      }
    }
  }
}
