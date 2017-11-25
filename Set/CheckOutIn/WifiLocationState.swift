import Foundation

internal final class WifiTripSummary: CustomStringConvertible, TripSummarizable, Codable, Equatable {
  let beginTimestamp: Date
  var beginLocation: WifiLocation
  let endTimestamp: Date
  var endLocation: WifiLocation
  var previousDwell: WifiDwellSummary?

  var tripDuration: TimeInterval {
    return endTimestamp.timeIntervalSince(beginTimestamp)
  }

  var description: String {
    return "start: \(Globals.dateFormatter.string(from: beginTimestamp)), duration: \(Globals.durationFormatter.string(from: tripDuration)!)"
  }

  var summary: TripSummary {
    return TripSummary(leftId: beginLocation.id, dwellDuration: previousDwell?.duration, dwellEndTimestamp: previousDwell?.endTimestamp, dwellBeginTimestamp: previousDwell?.beginTimestamp, rightId: endLocation.id, rightStart: endTimestamp, tripDuration: tripDuration)
  }

  init(beginTimestamp: Date, beginLocation: WifiLocation, endTimestamp: Date, endLocation: WifiLocation, previousDwell: WifiDwellSummary?) {
    self.previousDwell = previousDwell
    self.beginTimestamp = beginTimestamp
    self.beginLocation = beginLocation
    self.endTimestamp = endTimestamp
    self.endLocation = endLocation
  }

  static func ==(lhs: WifiTripSummary, rhs: WifiTripSummary) -> Bool {
    return lhs.beginTimestamp == rhs.beginTimestamp
      && lhs.beginLocation == rhs.beginLocation
      && lhs.endTimestamp == rhs.endTimestamp
      && lhs.endLocation == rhs.endLocation
      && lhs.previousDwell == rhs.previousDwell
  }
}

internal final class WifiDwellSummary: CustomStringConvertible, DwellSummarizable, Codable, Equatable {
  let beginTimestamp: Date
  var location: WifiLocation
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

  init(beginTimestamp: Date, location: WifiLocation, endTimestamp: Date) {
    self.beginTimestamp = beginTimestamp
    self.location = location
    self.endTimestamp = endTimestamp
  }

  static func ==(lhs: WifiDwellSummary, rhs: WifiDwellSummary) -> Bool {
    return lhs.beginTimestamp == rhs.beginTimestamp
      && lhs.location == rhs.location
      && lhs.endTimestamp == rhs.endTimestamp
  }
}

internal final class WifiLocationState {
  // TODO: Should there be a max limit on trip durtation/dwell time?
  // Issue #173
  enum WifiState: Equatable {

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

    static func ==(lhs: WifiLocationState.WifiState, rhs: WifiLocationState.WifiState) -> Bool {
      switch (lhs, rhs) {
      case (.place(let location1, let begin1, let tripSummary1), .place(let location2, let begin2, let tripSummary2)):
        return location1 == location2 && begin1 == begin2 && tripSummary1 == tripSummary2
      case (.trip(let begin1, let from1, let dwellSummary1), .trip(let begin2, let from2, let dwellSummary2)):
        return begin1 == begin2 && from1 == from2 && dwellSummary1 == dwellSummary2
      case (.unknown, .unknown):
        return true
      default:
        return false
      }
    }
  }

  let currentState: Variable<WifiLocationState.WifiState> = Variable(.unknown)

  init(state: WifiState? = nil) {
    currentState.value = state ?? .unknown
  }

  func update(withEvent event: WifiVisitEvent, onWifi wifi: WifiLocation) {
    switch event.action {
    case .arrive(let arrivalTime):
      // If were were already at a place and it is the same as the new arrival, ignore the new arrival
      if case .place(let existingPlace, _, _) = currentState.value, existingPlace.id == wifi.id {
        return
      }
      SetSDK.instance.notifier.displayNotification(title: "Arrived (wifi)", body: wifi.ssid)

      // Check if we were on a trip and create a transition if so
      var tripSummary: WifiTripSummary?
      if case .trip(let begin, let beginLocation, let dwellSummary) = currentState.value {

        // Create new trip summary
        tripSummary = WifiTripSummary(beginTimestamp: begin,
                                      beginLocation: beginLocation,
                                      endTimestamp: arrivalTime,
                                      endLocation: wifi,
                                      previousDwell: dwellSummary)
        SetSDK.instance.notifier.displayNotification(title: "Wifi Trip Summary", body: tripSummary!.description)
      }

      currentState.value = .place(location: wifi, begin: arrivalTime, tripSummary: tripSummary)

    case .depart(_, let departureTime):
      // If we somehow get another departure for a trip we're already on, ignore the new departure
      if case .trip(_, let existingLocation, _) = currentState.value, existingLocation.id == wifi.id {
        return
      }
      SetSDK.instance.notifier.displayNotification(title: "Departed (wifi)", body: wifi.ssid)

      // If we were dwelling and our departure is from the same place as we were dwelling, create a dwell summary
      var dwellSummary: WifiDwellSummary?
      if case .place(let dwellingLocation, let begin, _) = currentState.value, dwellingLocation.id == wifi.id {
        dwellSummary = WifiDwellSummary(beginTimestamp: begin,
                                        location: dwellingLocation,
                                        endTimestamp: departureTime)
        SetSDK.instance.notifier.displayNotification(title: "Wifi Dwell Summary", body: dwellSummary!.description)
      }

      currentState.value = .trip(begin: departureTime, from: wifi, dwellSummary: dwellSummary)
    }
  }

  func handle(merged: SketchUpdate<WifiLocation>.MergedItems) {

    if case .place(let location, let begin, let tripSummary) = currentState.value {
      if tripSummary?.previousDwell?.location.id == merged.removed.id {
        tripSummary?.previousDwell?.location = merged.updated
      }
      if tripSummary?.beginLocation.id == merged.removed.id {
        tripSummary?.beginLocation = merged.updated
      }
      if tripSummary?.endLocation.id == merged.removed.id {
        tripSummary?.endLocation = merged.updated
      }
      if location.id == merged.removed.id {
        currentState.value = .place(location: merged.updated, begin: begin, tripSummary: tripSummary)
      }
    }

    if case .trip(let begin, let from, let dwellSummary) = currentState.value {
      if dwellSummary?.location.id == merged.removed.id {
        dwellSummary?.location = merged.updated
      }
      if from.id == merged.removed.id {
        currentState.value = .trip(begin: begin, from: merged.updated, dwellSummary: dwellSummary)
      }
    }
  }

  func handle(removed: WifiLocation) {

    if case .place(let location, let begin, let tripSummary) = currentState.value {
      if tripSummary?.previousDwell?.location.id == removed.id {
        tripSummary?.previousDwell = nil
      }
      if tripSummary?.beginLocation.id == removed.id {
        currentState.value = .place(location: location, begin: begin, tripSummary: nil)
      }
      if tripSummary?.endLocation.id == removed.id {
        currentState.value = .place(location: location, begin: begin, tripSummary: nil)
      }
      if location.id == removed.id {
        currentState.value = .unknown
      }
    }

    if case .trip(let begin, let from, let dwellSummary) = currentState.value {
      if dwellSummary?.location.id == removed.id {
        currentState.value = .trip(begin: begin, from: from, dwellSummary: nil)
      }
      if from.id == removed.id {
        currentState.value = .unknown
      }
    }
  }
}
