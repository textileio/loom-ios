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

  func match() -> ContextMatch {
    let match = ContextMatch()
    guard let state = state.value else {
      return ContextMatch()
    }
    match.result = true
    match.info[name] = [
      "start": (state.bounds.rawBounds.start ?? now).milliseconds,
      "duration": state.bounds.duration ?? 0,
      "confidence": state.confidence
    ]
    return match
  }
}

extension ContextProducer where E == PlaceContextState {

  func match(type: PlaceType, ignoreNilPlaceWithAnyType: Bool = false) -> ContextMatch {
    let match = ContextMatch()
    if var info = matchPlace(type: type, place: state.value?.place) {
      match.result = true
      info["start"] = (state.value?.bounds.rawBounds.start ?? now).milliseconds
      info["duration"] = state.value?.bounds.duration ?? 0
      info["confidence"] = state.value?.confidence ?? 0
      match.info[name] = info
    }
    return match
  }
}

extension ContextProducer where E == TripContextState {

  func match(type: TripType, from: PlaceType, to: PlaceType) -> ContextMatch {
    let match = ContextMatch()
    guard let trip = state.value?.trip,
          let fromInfo = matchPlace(type: from, place: trip.start),
          let toInfo = matchPlace(type: to, place: trip.end, ignoreNilPlaceWithAnyType: true) else {
      return match
    }

    switch type {
    case .any:
      match.result = true
    case .walking:
      match.result = trip.mode == .walking
    case .running:
      match.result = trip.mode == .running
    case .cycling:
      match.result = trip.mode == .cycling
    case .automotive:
      match.result = trip.mode == .automotive
    }

    var info: [String : Any] = [
      "from": fromInfo,
      "to": toInfo,
      "mode": trip.mode.rawValue,
      "distance": trip.distance,
      "start": (state.value?.bounds.rawBounds.start ?? now).milliseconds,
      "duration": state.value?.bounds.duration ?? 0,
      "confidence": state.value?.confidence ?? 0
    ]
    if toInfo.count > 0 {
      info["to"] = toInfo
    }
    match.info[name] = info

    return match
  }
}

extension ContextProducer where E == CycleContextState {

  func match(type: PlaceType, interval: TimeInterval) -> ContextMatch {
    let match = ContextMatch()
    guard let state = state.value else {
      return match
    }
    for (i, place) in state.places.enumerated() {
      if var info = matchPlace(type: type, place: place),
         let offset = state.offsets[safe: i] {
        if interval >= offset {
          match.result = true
          info["arrivalTime"] = state.from.addingTimeInterval(offset).milliseconds
          info["arrivalTimeLocal"] = state.from.addingTimeInterval(offset).iso8601Local
          info["confidence"] = state.confidence
          info["fromTime"] = state.from.milliseconds
          info["fromTimeLocal"] = state.from.iso8601Local
          info["offsets"] = state.offsets.map { String($0) }.joined(separator: ",")
          info["places"] = state.places.map {
            "[\($0.location?.latitude ?? 0.0),\($0.location?.longitude ?? 0.0)]"
          }.joined(separator: ",")
          info["placesLabels"] = state.places.map { $0.labels.joined(separator: "+") }.joined(separator: ",")
          info["placesIds"] = state.places.map { $0.id }.joined(separator: ",")
          info["stepsRemaining"] = i
          match.info[name] = info
          break
        }
      }
    }
    return match
  }
}

extension ContextProducer where E == PlaceContextState, T: CurrentPlaceProvider {

  func produce(input: (T, Feature)) -> PlaceContextState? {
    guard reduce(input: input) else {
      return nil
    }
    let place = Place(id: input.0.place.id,
                      location: input.0.place.location,
                      labels: input.0.place.labels)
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
                      labels: input.0.trip.startLabels)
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
    let start: Place = Place(id: input.0.trip.startId,
                             location: input.0.trip.startLocation,
                             labels: input.0.trip.startLabels)
    let distance: Double = input.0.trip.distance ?? 0
    let mode: TripMode = input.0.trip.mode ?? .unknown

    // If from-place has a physical location, try predicting destination
    // TODO: Make this work for all wifi locations too
    var end: Place?
    if let endId = input.0.trip.endId {
      end = Place(id: endId,
                  location: input.0.trip.endLocation,
                  labels: input.0.trip.endLabels ?? [])
    }

    let tripId: String = state.value?.trip.id ?? UUID().uuidString
    let trip = Trip(id: tripId, start: start, end: end, distance: distance, mode: mode)
    return TripContextState(name: name,
                            bounds: .current(start: input.0.trip.start, end: input.0.trip.end),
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
                             bounds: .current(start: input.0.from,
                                              end: DatePrediction(end, confidence: input.0.likelihood)),
                             confidence: input.0.likelihood,
                             places: input.0.places,
                             offsets: input.0.offsets,
                             from: input.0.from)
  }
}

private func matchPlace(type: PlaceType, place: Place?, ignoreNilPlaceWithAnyType: Bool = false) -> [String : Any]? {
  switch type {
  case .any:
    if ignoreNilPlaceWithAnyType {
      break
    }
    guard place != nil else {
      return nil
    }
  case .location(let target):
    guard let place = place,
          let location = place.location else {
      return nil
    }
    let coordinate = CLLocation(latitude: location.latitude, longitude: location.longitude)
    guard target.distance(from: coordinate) < 100 else {
      return nil
    }
  case .home:
    guard let place = place, place.labels.contains("home") else {
      return nil
    }
  case .work:
    guard let place = place, place.labels.contains("work") else {
      return nil
    }
  case .labeled(let label):
    guard let place = place, place.labels.contains(label) else {
      return nil
    }
  }
  guard let place = place else {
    return [:]
  }
  var info: [String : Any] = [
    "id": place.id
  ]
  if let location = place.location {
    info["location"] = [location.longitude, location.latitude]
  }
  info["labels"] = place.labels.joined(separator: ",")
  return info
}
