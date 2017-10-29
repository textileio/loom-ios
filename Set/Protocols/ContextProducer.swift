import Foundation
import CoreLocation

internal protocol ContextProducer: StateProducer where E: State, I == (T, Feature) {
  associatedtype T
  func set(state: E?) -> Self
  func reduce(input: I) -> Bool
}

extension ContextProducer {

  func set(state: E?) -> Self {
    self.state.value = state
    return self
  }
}

extension ContextProducer where E == ContextState {

  func produce(input: (T, Feature)) -> ContextState? {
    guard reduce(input: input) else {
      return nil
    }
    let start: Date = state.value?.bounds.rawBounds.start ?? now
    return ContextState(name: name,
                        bounds: .current(start: start, end: nil),
                        confidence: 1)
  }

  func match() -> Bool {
    return state.value != nil
  }
}

extension ContextProducer where E == PlaceContextState {

  func match(type: PlaceType, ignoreNilPlaceWithAnyType: Bool = false) -> Bool {
    return matchPlace(type: type, place: state.value?.place)
  }
}

extension ContextProducer where E == TripContextState {

  func match(type: TripType, from: PlaceType, to: PlaceType) -> (Bool, ContextEventInfo?) {
    guard let trip = state.value?.trip,
          matchPlace(type: from, place: trip.start),
          matchPlace(type: to, place: trip.end, ignoreNilPlaceWithAnyType: true)
      else {
      return (false, nil)
    }

    switch type {
    case .any:
      return (true, nil)
    case .walking:
      return (trip.mode == .walking, nil)
    case .running:
      return (trip.mode == .running, nil)
    case .cycling:
      return (trip.mode == .cycling, nil)
    case .automotive:
      return (trip.mode == .automotive, nil)
    }
  }
}

extension ContextProducer where E == CycleContextState {

  func match(type: PlaceType, interval: TimeInterval) -> (Bool, ContextEventInfo?) {
    guard let state = state.value else {
      return (false, nil)
    }
    var isMatch: Bool = false
    var info: ContextEventInfo?
    for (i, place) in state.places.enumerated() {
      if matchPlace(type: type, place: place),
         let offset = state.offsets[safe: i] {
        if interval >= offset {
          isMatch = true
          info = ContextEventInfo(key: name,
                                  info: [
                                    "arrivalTime": state.from.addingTimeInterval(offset),
                                    "stepsRemaining": i,
                                    "confidence": state.confidence
                                  ])
          break
        }
      }
    }
    return (isMatch, info)
  }
}

extension ContextProducer where E == PlaceContextState, T: CurrentPlaceProvider {

  func produce(input: (T, Feature)) -> PlaceContextState? {
    guard reduce(input: input) else {
      return nil
    }
    let place = Place(id: input.0.place.id,
                      location: input.0.place.location,
                      label: input.0.place.label)
    return PlaceContextState(name: name,
                             bounds: .current(start: input.0.place.start, end: nil),
                             confidence: 1,
                             place: place)
  }
}

extension ContextProducer where E == PlaceContextState, T: CurrentTripProvider {

  func produce(input: (T, Feature)) -> PlaceContextState? {
    guard reduce(input: input) else {
      return nil
    }
    let place = Place(id: input.0.trip.startId,
                      location: input.0.trip.startLocation,
                      label: input.0.trip.startLabel)
    return PlaceContextState(name: name,
                             bounds: .current(start: input.0.trip.start, end: nil),
                             confidence: 1,
                             place: place)
  }
}

extension ContextProducer where E == TripContextState, T: CurrentTripProvider {

  func produce(input: (T, Feature)) -> TripContextState? {
    guard reduce(input: input) else {
      return nil
    }
    let from: Place = Place(id: input.0.trip.startId,
                            location: input.0.trip.startLocation,
                            label: input.0.trip.startLabel)
    let distance: Double = input.0.trip.distance ?? 0
    let mode: TripMode = input.0.trip.mode ?? .unknown

    // If from-place has a physical location, try predicting destination
    // TODO: Make this work for all wifi locations too
    if let startLocation = input.0.trip.startLocation,
       let destination = SetSDK.getDestination(from: startLocation,
                                               atTime: input.0.trip.start,
                                               depth: 1)?.first {

      let trip = Trip(id: destination.trip.id,
                      start: from,
                      end: destination.trip.end,
                      distance: distance,
                      mode: mode)
      return TripContextState(name: name,
                              bounds: destination.bounds,
                              confidence: destination.confidence,
                              trip: trip)
    }

    let tripId: String = state.value?.trip.id ?? UUID().uuidString
    let trip = Trip(id: tripId, start: from, distance: distance, mode: mode)
    return TripContextState(name: name,
                            bounds: .current(start: input.0.trip.start, end: nil),
                            confidence: 1,
                            trip: trip)
  }
}

extension ContextProducer where E == CycleContextState, T == CurrentCycle {

  func produce(input: (T, Feature)) -> CycleContextState? {
    guard reduce(input: input) else {
      return nil
    }
    let end: Date = input.0.from.addingTimeInterval(input.0.offsets.last ?? 0)

    return CycleContextState(name: name,
                             bounds: .future(start: DatePrediction(input.0.from),
                                             end: DatePrediction(end, confidence: input.0.likelihood)),
                             confidence: input.0.likelihood,
                             places: input.0.places,
                             offsets: input.0.offsets,
                             from: input.0.from)
  }
}

private func matchPlace(type: PlaceType, place: Place?, ignoreNilPlaceWithAnyType: Bool = false) -> Bool {
  switch type {
  case .any:
    if ignoreNilPlaceWithAnyType {
      break
    }
    guard place != nil else {
      return false
    }
  case .location(let target):
    guard let place = place,
          let location = place.location else {
      return false
    }
    let coordinate = CLLocation(latitude: location.latitude, longitude: location.longitude)
    guard target.distance(from: coordinate) < 100 else {
      return false
    }
  case .home:
    guard let place = place, place.label == "home" else {
      return false
    }
  case .work:
    guard let place = place, place.label == "work" else {
      return false
    }
  case .labeled(let label):
    guard let place = place, place.label == label else {
      return false
    }
  }
  return true
}
