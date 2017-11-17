import Foundation

internal struct WifiTripSummary: CustomStringConvertible, TripSummarizable {
  let previousDwell: WifiDwellSummary?
  let beginTimestamp: Date
  let beginLocation: WifiLocation
  let endTimestamp: Date
  let endLocation: WifiLocation

  var tripDuration: TimeInterval {
    return endTimestamp.timeIntervalSince(beginTimestamp)
  }

  var description: String {
    return "start: \(Globals.dateFormatter.string(from: beginTimestamp)), duration: \(Globals.durationFormatter.string(from: tripDuration)!)"
  }

  var summary: TripSummary {
    return TripSummary(leftId: beginLocation.id, dwellDuration: previousDwell?.duration, dwellEndTimestamp: previousDwell?.endTimestamp, dwellBeginTimestamp: previousDwell?.beginTimestamp, rightId: endLocation.id, rightStart: endTimestamp, tripDuration: tripDuration)
  }
}

internal struct WifiDwellSummary: CustomStringConvertible, DwellSummarizable {
  let beginTimestamp: Date
  let location: WifiLocation
  let endTimestamp: Date

  var duration: TimeInterval {
    return endTimestamp.timeIntervalSince(beginTimestamp)
  }

  var description: String {
    return "start: \(Globals.dateFormatter.string(from: beginTimestamp)), duration: \(Globals.durationFormatter.string(from: duration)!)"
  }

  var summary: DwellSummary {
    return DwellSummary(beginTimestamp: beginTimestamp, placeId: location.id, endTimestamp: endTimestamp, duration: duration)
  }
}

internal final class WifiLocationState {
  // TODO: Should there be a max limit on trip durtation/dwell time?
  // Issue #173
  enum WifiState {
    case place(location: WifiLocation, begin: Date, tripSummary: WifiTripSummary?)
    case trip(begin: Date, from: WifiLocation, dwellSummary: WifiDwellSummary?)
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

    var associatedLocation: WifiLocation? {
      switch self {
      case .place(let location, _, _):
        return location
      case .trip(_, let from, _):
        return from
      case .unknown:
        return nil
      }
    }
  }

  let realmMapper: RealmMapper?
  let currentState: Variable<WifiLocationState.WifiState> = Variable(.unknown)
  private(set) var completedTrip: WifiTripSummary?
  private(set) var completedDwell: WifiDwellSummary?

  init(realmMapper: RealmMapper? = nil) {
    self.realmMapper = realmMapper
    if let realmMapper = realmMapper {
      let state = realmMapper.realm.object(ofType: RealmWifiState.self, forPrimaryKey: RealmWifiState.keyValue)
        .flatMap({ WifiLocationState.WifiState(persisted: $0) })
      currentState.value = state ?? .unknown
    } else {
      currentState.value = .unknown
    }
  }

  func update(withEvent event: WifiVisitEvent, onWifi wifi: WifiLocation) {
    switch event.action {
    case .arrive(let arrivalTime):
      // If were were already at a place and it is the same as the new arrival, ignore the new arrival
      if case .place(let existingPlace, _, _) = currentState.value, existingPlace.id == wifi.id {
        return
      }

      // Clear last completed dwell
      completedDwell = nil

      SetSDK.instance.notifier.displayNotification(title: "Arrived (wifi)", body: wifi.ssid)

      // Check if we were on a trip and create a transition if so
      var tripSummary: WifiTripSummary?
      if case .trip(let begin, let beginLocation, let dwellSummary) = currentState.value {

        // Create new trip summary
        tripSummary = WifiTripSummary(
          previousDwell: dwellSummary,
          beginTimestamp: begin,
          beginLocation: beginLocation,
          endTimestamp: arrivalTime,
          endLocation: wifi
        )
        SetSDK.instance.notifier.displayNotification(title: "Wifi Trip Summary", body: tripSummary!.description)

        // Save trip summary
        completedTrip = tripSummary
      }

      currentState.value = .place(location: wifi, begin: arrivalTime, tripSummary: tripSummary)

      if let realmMapper = realmMapper {
        realmMapper.write(currentState.value)
      }

    case .depart(_, let departureTime):
      // If we somehow get another departure for a trip we're already on, ignore the new departure
      if case .trip(_, let existingLocation, _) = currentState.value, existingLocation.id == wifi.id {
        return
      }

      // Clear last completed trip
      completedTrip = nil

      SetSDK.instance.notifier.displayNotification(title: "Departed (wifi)", body: wifi.ssid)

      // If we were dwelling and our departure is from the same place as we were dwelling, create a dwell summary
      var dwellSummary: WifiDwellSummary?
      if case .place(let dwellingLocation, let begin, _) = currentState.value, dwellingLocation.id == wifi.id {
        dwellSummary = WifiDwellSummary(
          beginTimestamp: begin,
          location: dwellingLocation,
          endTimestamp: departureTime
        )
        completedDwell = dwellSummary
        SetSDK.instance.notifier.displayNotification(title: "Wifi Dwell Summary", body: dwellSummary!.description)
      }

      currentState.value = .trip(begin: departureTime, from: wifi, dwellSummary: dwellSummary)

      if let realmMapper = realmMapper {
        realmMapper.write(currentState.value)
      }
    }
  }

  // We'll leave the completed trip and dwell states alone for now. Anyone interested in
  // that data has already consumed it by now, and should handle cluster removals and merges on their own.
  func handleMerge(_ merged: SketchUpdate<WifiLocation>.MergedItems) {
    if case .place(let currentLocation, let currentBegin, let currentTripSummary) = currentState.value,
       currentLocation.id == merged.removed.id {
      currentState.value = .place(location: merged.updated, begin: currentBegin, tripSummary: currentTripSummary)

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

  func handleRemove(location: WifiLocation) {
    if case .place(let currentPlace, _, _) = currentState.value, currentPlace.id == location.id {
      currentState.value = .unknown

      if let realmMapper = realmMapper {
        realmMapper.write(currentState.value)
      }

    } else if case .trip(_, let from, _) = currentState.value, from.id == location.id {
      currentState.value = .unknown

      if let realmMapper = realmMapper {
        realmMapper.write(currentState.value)
      }
    }
  }
}
