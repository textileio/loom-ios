import Foundation

internal protocol ContextProducer: Producer {
  associatedtype T
  typealias I = (T, Feature)
  func reduce(input: (T, Feature)) -> Bool
}

extension ContextProducer where E == ContextState, I == (T, Feature) {

  func produce(input: (T, Feature)) -> ContextState? {
    guard reduce(input: input) else { return nil }
    let start: Date = state.value?.bounds.rawBounds.start ?? now
    return ContextState(name: name,
                        bounds: .current(start: start, end: nil),
                        confidence: 1)
  }

}

extension ContextProducer where E == PlaceContextState, I == (T, Feature), T: CurrentPlaceProvider {

  func produce(input: (T, Feature)) -> PlaceContextState? {
    guard reduce(input: input) else { return nil }
    let place = Place(id: input.0.place.id, location: input.0.place.location, label: input.0.place.label)
    return PlaceContextState(name: name,
                             bounds: .current(start: input.0.place.start, end: nil),
                             confidence: 1, place: place)
  }

}
