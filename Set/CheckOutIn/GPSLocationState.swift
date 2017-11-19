import Foundation
import CoreLocation

internal final class GPSTripSummary: CustomStringConvertible, TripSummarizable {
  let beginTimestamp: Date
  var beginPlace: Cluster
  let endTimestamp: Date
  var endPlace: Cluster
  let route: [GPSPoint]
  let distance: CLLocationDistance
  let primaryMode: ActivityType
  var previousDwell: GPSDwellSummary?

  var tripDuration: TimeInterval {
    return endTimestamp.timeIntervalSince(beginTimestamp)
  }

  var description: String {
    return "start: \(Globals.dateFormatter.string(from: beginTimestamp)), duration: \(Globals.durationFormatter.string(from: tripDuration)!), distance: \(distance), mode: \(primaryMode.description)"
  }

  var summary: TripSummary {
    return TripSummary(leftId: beginPlace.id, dwellDuration: previousDwell?.duration, dwellEndTimestamp: previousDwell?.endTimestamp, dwellBeginTimestamp: previousDwell?.beginTimestamp, rightId: endPlace.id, rightStart: endTimestamp, tripDuration: tripDuration)
  }

  init(beginTimestamp: Date, beginPlace: Cluster, endTimestamp: Date, endPlace: Cluster, route: [GPSPoint], distance: CLLocationDistance, primaryMode: ActivityType, previousDwell: GPSDwellSummary?) {
    self.beginTimestamp = beginTimestamp
    self.beginPlace = beginPlace
    self.endTimestamp = endTimestamp
    self.endPlace = endPlace
    self.route = route
    self.distance = distance
    self.primaryMode = primaryMode
    self.previousDwell = previousDwell
  }
}

internal final class GPSDwellSummary: CustomStringConvertible, DwellSummarizable {
  let beginTimestamp: Date
  var place: Cluster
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

  init(beginTimestamp: Date, place: Cluster, endTimestamp: Date) {
    self.beginTimestamp = beginTimestamp
    self.place = place
    self.endTimestamp = endTimestamp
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
  let tripMonitor: GPSTripMonitor

  init(realmMapper: RealmMapper? = nil, routeProvider: GPSRouteManager) {
    self.realmMapper = realmMapper

    // TODO: Load these from trip state in new world
    let tripRoute: [GPSPoint] = []
    let tripActivities: [ActivityRecord] = []

    let state = realmMapper?.realm.object(ofType: RealmGPSState.self, forPrimaryKey: RealmGPSState.keyValue)
      .flatMap({ GPSLocationState.State(persisted: $0) })
    currentState.value = state ?? .unknown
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
      SetSDK.instance.notifier.displayNotification(title: "Arrived", body: cluster.id)

      // Check if we were on a trip and create a transition if so
      var tripSummary: GPSTripSummary?
      if case .trip(let begin, let beginPlace, let dwellSummary) = currentState.value {

        // Create new trip summary
        tripSummary = GPSTripSummary(beginTimestamp: begin,
                                     beginPlace: beginPlace,
                                     endTimestamp: arrivalTime,
                                     endPlace: cluster,
                                     route: tripMonitor.route,
                                     distance: tripMonitor.distance,
                                     primaryMode: ActivityType.pimaryMode(activities: tripMonitor.activities),
                                     previousDwell: dwellSummary)
        SetSDK.instance.notifier.displayNotification(title: "Trip Summary", body: tripSummary!.description)
      }
      currentState.value = .place(cluster: cluster, begin: arrivalTime, tripSummary: tripSummary)

    case .depart(_, let departureTime):
      // If we somehow get another departure for a trip we're already on, ignore the new departure
      if case .trip(_, let existingPlace, _) = currentState.value, existingPlace.id == cluster.id {
        return
      }
      SetSDK.instance.notifier.displayNotification(title: "Departed", body: cluster.id)

      // If we were dwelling and our departure is from the same place as we were dwelling, create a dwell summary
      var dwellSummary: GPSDwellSummary?
      if case .place(let dwellingPlace, let begin, _) = currentState.value, dwellingPlace.id == cluster.id {
        dwellSummary = GPSDwellSummary(beginTimestamp: begin,
                                       place: dwellingPlace,
                                       endTimestamp: departureTime)
        SetSDK.instance.notifier.displayNotification(title: "Dwell Summary", body: dwellSummary!.description)
      }
      let coord = CLLocationCoordinate2D(latitude: cluster.median[1], longitude: cluster.median[0])
      let location = CLLocation(coordinate: coord, altitude: 0, horizontalAccuracy: event.horizontalAccuracy, verticalAccuracy: 0, timestamp: departureTime)
      currentState.value = .trip(begin: departureTime, from: cluster, dwellSummary: dwellSummary)

      tripMonitor.stop()
      tripMonitor.start(withPoint: GPSPoint(location: location))
    }
  }

  func handle(merged: SketchUpdate<Cluster>.MergedItems) {

    if case .place(let cluster, let begin, let tripSummary) = currentState.value {
      if tripSummary?.previousDwell?.place.id == merged.removed.id {
        tripSummary?.previousDwell?.place = merged.updated
      }
      if tripSummary?.beginPlace.id == merged.removed.id {
        tripSummary?.beginPlace = merged.updated
      }
      if tripSummary?.endPlace.id == merged.removed.id {
        tripSummary?.endPlace = merged.updated
      }
      if cluster.id == merged.removed.id {
        currentState.value = .place(cluster: merged.updated, begin: begin, tripSummary: tripSummary)
      }
    }

    if case .trip(let begin, let from, let dwellSummary) = currentState.value {
      if dwellSummary?.place.id == merged.removed.id {
        dwellSummary?.place = merged.updated
      }
      if from.id == merged.removed.id {
        currentState.value = .trip(begin: begin, from: merged.updated, dwellSummary: dwellSummary)
      }
    }
  }

  func handle(removed: Cluster) {

    if case .place(let cluster, let begin, let tripSummary) = currentState.value {
      if tripSummary?.previousDwell?.place.id == removed.id {
        tripSummary?.previousDwell = nil
      }
      if tripSummary?.beginPlace.id == removed.id {
        currentState.value = .place(cluster: cluster, begin: begin, tripSummary: nil)
      }
      if tripSummary?.endPlace.id == removed.id {
        currentState.value = .place(cluster: cluster, begin: begin, tripSummary: nil)
      }
      if cluster.id == removed.id {
        currentState.value = .unknown
      }
    }

    if case .trip(let begin, let from, let dwellSummary) = currentState.value {
      if dwellSummary?.place.id == removed.id {
        currentState.value = .trip(begin: begin, from: from, dwellSummary: nil)
      }
      if from.id == removed.id {
        currentState.value = .unknown
      }
    }
  }
}
