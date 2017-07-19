import Foundation
import RxSwift

class TripState: NSObject {

  // THis thing will keep track of route and activity type and whatever else

  func stopCollection() {

  }

}

struct TripSummary {
  let beginTimestamp: Date
  let beginPlace: Cluster
  let endTimestamp: Date
  let endPlace: Cluster
  // route
  // mode
}

struct DwellSummary {
  let beginTimestamp: Date
  let place: Cluster
  let endTimestamp: Date
  var duration: TimeInterval {
    return endTimestamp.timeIntervalSince(beginTimestamp)
  }
}

class UserState {

  // TODO: Handle merges and deletions!!!

  enum State {
    case place(cluster: Cluster, begin: Date)
    case trip(beginning: Date, from: Cluster, tripState: TripState)
    case unknown
  }

  let currentState: Variable<State> = Variable(.unknown)
  let completedTrip: Variable<TripSummary?> = Variable(nil)
  let completedDwell: Variable<DwellSummary?> = Variable(nil)

  func update(withEvent event: VisitsEvent, onPlace place: Cluster) {
    switch event.action {
    case .arrive:
      // If were were already at a place and it is the same as the new arrival, ignore the new arrival
      if case .place(let existingPlace, _) = currentState.value, existingPlace.id == place.id {
        return
      }
      // Check if we were on a trip and create a transition if so
      if case .trip(let beginning, let beginPlace, let tripState) = currentState.value {
        tripState.stopCollection()
        completedTrip.value = TripSummary(
          beginTimestamp: beginning,
          beginPlace: beginPlace,
          endTimestamp: event.timestamp,
          endPlace: place
        )
      }
      currentState.value = .place(cluster: place, begin: event.timestamp)
    case .depart:
      // If we somehow get another departure for a trip we're already on, ignore the new departure
      if case .trip(_, let existingPlace, _) = currentState.value, existingPlace.id == place.id {
        return
      }
      // If we were dwelling and our departure is from the same place as we were dwelling, create a dwell summary
      if case .place(let dwellingPlace, let beginning) = currentState.value, dwellingPlace.id == place.id {
        completedDwell.value = DwellSummary(
          beginTimestamp: beginning,
          place: dwellingPlace,
          endTimestamp: event.timestamp
        )
      }
      currentState.value = .trip(beginning: event.timestamp, from: place, tripState: TripState())
    }
  }

}
