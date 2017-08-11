import Foundation
import RxSwift

protocol TripSummarizable {
  var summary: TripSummary { get }
}

struct TripSummary {
  let leftId: String
  let dwellDuration: Double?
  let dwellEndTimestamp: Date?
  let dwellBeginTimestamp: Date?
  let rightId: String
  let rightStart: Date
  let tripDuration: TimeInterval
}

protocol DwellSummarizable {
  var summary: DwellSummary { get }
}

struct DwellSummary {
  let beginTimestamp: Date
  let placeId: String
  let endTimestamp: Date
  var duration: TimeInterval
}

struct WifiTripSummary: CustomStringConvertible, TripSummarizable {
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

struct WifiDwellSummary: CustomStringConvertible, DwellSummarizable {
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

class WifiLocationState {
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
        return Date().timeIntervalSince(begin)
      case .trip(let begin, _, _):
        return Date().timeIntervalSince(begin)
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

  let currentState: Variable<WifiLocationState.WifiState> = Variable(.unknown)
  let completedTrip: Variable<WifiTripSummary?> = Variable(nil)
  let completedDwell: Variable<WifiDwellSummary?> = Variable(nil)

  lazy private(set) var completedTrips: Observable<WifiTripSummary> = self.completedTrip
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }

  lazy private(set) var completedDwells: Observable<WifiDwellSummary> = self.completedDwell
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }

  // TODO: Issue #214
  // Simple proposal for muting the outputs of WifiLocationState when Geo is available
  // Simply toggle the muteWifiEvents externally and they'll stop coming out
  // but the internal state will keep updating so that it is ready to go
  var muteWifiEvents = false
  func completeDwell(_ dwell: WifiDwellSummary) {
    if !muteWifiEvents {
      completedDwell.value = dwell
    }
  }
  func completeTrip(_ trip: WifiTripSummary) {
    if !muteWifiEvents {
      completedTrip.value = trip
    }
  }

  init(state: WifiLocationState.WifiState) {
    self.currentState.value = state
  }

  func update(withEvent event: WifiVisitsEvent, onWifi wifi: WifiLocation) {
    switch event.action {
    case .arrive:
      // If were were already at a place and it is the same as the new arrival, ignore the new arrival
      if case .place(let existingPlace, _, _) = currentState.value, existingPlace.id == wifi.id {
        return
      }

      SetSDK.instance.notifier.displayNotification(title: "Arrived", body: wifi.id)

      // Check if we were on a trip and create a transition if so
      var tripSummary: WifiTripSummary?
      if case .trip(let begin, let beginLocation, let dwellSummary) = currentState.value {

        // Create new trip summary
        tripSummary = WifiTripSummary(
          previousDwell: dwellSummary,
          beginTimestamp: begin,
          beginLocation: beginLocation,
          endTimestamp: event.primaryTimestamp,
          endLocation: wifi
        )

        // Finally, update current trip summary
        completeTrip(tripSummary)

        SetSDK.instance.notifier.displayNotification(title: "Trip Summary", body: tripSummary!.description)
      }
      currentState.value = .place(location: wifi, begin: event.primaryTimestamp, tripSummary: tripSummary)
    case .depart:
      // If we somehow get another departure for a trip we're already on, ignore the new departure
      if case .trip(_, let existingLocation, _) = currentState.value, existingLocation.id == wifi.id {
        return
      }

      SetSDK.instance.notifier.displayNotification(title: "Departed", body: wifi.bssid)

      // If we were dwelling and our departure is from the same place as we were dwelling, create a dwell summary
      var dwellSummary: WifiDwellSummary?
      if case .place(let dwellingLocation, let begin, _) = currentState.value, dwellingLocation.id == wifi.id {
        dwellSummary = WifiDwellSummary(
          beginTimestamp: begin,
          location: dwellingLocation,
          endTimestamp: event.primaryTimestamp
        )
        completeDwell(dwellSummary!)
        SetSDK.instance.notifier.displayNotification(title: "Dwell Summary", body: dwellSummary!.description)
      }

      currentState.value = .trip(begin: event.primaryTimestamp, from: wifi, dwellSummary: dwellSummary)
    }
  }

  // We'll leave the completed trip and dwell states alone for now. Anyone interested in
  // that data has already consumed it by now, and should handle cluster removals and merges on their own.

  // TODO: Verify that Cluster being a reference type guarantees that updates to a Cluster upstream are visible
  // in our references to the same cluster here.
  // Issue #174

  func handleMerge(_ merged: SketchUpdate<WifiLocation>.MergedItems) {
    if case .place(let currentLocation, let currentBegin, let currentTripSummary) = currentState.value, currentLocation.id == merged.removed.id {
      currentState.value = .place(location: merged.updated, begin: currentBegin, tripSummary: currentTripSummary)
    } else if case .trip(let begin, let from, let dwellSummary) = currentState.value, from.id == merged.removed.id {
      currentState.value = .trip(begin: begin, from: merged.updated, dwellSummary: dwellSummary)
    }
  }

  func handleRemove(location: WifiLocation) {
    if case .place(let currentPlace, _, _) = currentState.value, currentPlace.id == location.id {
      currentState.value = .unknown
    } else if case .trip(_, let from, _) = currentState.value, from.id == location.id {
      currentState.value = .unknown
    }
  }
}
