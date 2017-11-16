import Foundation
import CoreLocation

public extension SetSDK {

  internal func getAllNext(fromState: PlaceContextState?, limit: Int? = 3) -> (states: [PlaceContextState?], timestamp: Date) {
    guard
      let fromState = fromState,
      let boundsEnd = fromState.bounds.rawBounds.end
      else { return ([nil], now) }
    if case .unknown = fromState.bounds { return ([], now) }

    var nextStates: [PlaceContextState?] = []
    let predictions = allNextFromMarkov(leftId: fromState.place.id,
                                        duration: fromState.bounds.duration,
                                        time: boundsEnd)

    let predictionLimit = limit ?? Int.max
    for i in 0..<min(predictions.count, predictionLimit) {
      let prediction = predictions[i]
      nextStates.append(getNextEnd(fromState: fromState, withPrediction: prediction))
    }
    return (nextStates, now)
  }

  internal func getAllNext(withDepth depth: StateDepth) -> (states: [[PlaceContextState?]], timestamp: Date) {
    return getAllNext(fromState: getNow().state, withDepth: depth)
  }

  internal func getAllNext(fromState: PlaceContextState?, withDepth depth: StateDepth) -> (states: [[PlaceContextState?]], timestamp: Date) {
    var allNextStates: [[PlaceContextState?]] = getAllNext(fromState: fromState).states.map { [$0] }
    for i in 0..<allNextStates.count {
      if let initState = allNextStates[i].first {
        for state in getNext(fromState: initState, withDepth: depth).states {
          allNextStates[i].append(state)
        }
      }
    }
    return (allNextStates, now)
  }
  
  internal func getNextEnd(fromState: PlaceContextState?, withPrediction prediction: MarkovPrediction?) -> PlaceContextState? {
    guard
      let fromState = fromState,
      let prediction = prediction
      else { return nil }
    // We have an idea when they'll be at a known state next
    // We just say with no confidence that the next state will start at that time

    // Look up the predicted next place from our existing places
    guard let existingSketchPlace = clustersSketch.find(byId: prediction.rightId) else {
      return nil
    }

    var label: String? = nil
    if let home = getNamedPlace(type: .home).first, existingSketchPlace.id == home.id {
      label = home.labels.first
    } else {
      let works = getNamedPlace(type: .work)
      if works.map({ $0.id }).contains(existingSketchPlace.id) {
        label = works.first?.labels.first
      }
    }
    // Make the next place for the next state
    var labels: [String] = []
    if let label = label {
      labels = [label]
    }
    let nextPlace = Place(id: existingSketchPlace.id,
                          location: CLLocationCoordinate2D(latitude: existingSketchPlace.median[1],
                                                           longitude: existingSketchPlace.median[0]),
                          labels: labels)

    var nextBounds = DatePrediction(prediction.arrival.date, window: 15 * 60.0, confidence: 0.0)
    if let p = nextFromMarkov(leftId: prediction.rightId,
                              duration: 0.0,
                              time: prediction.arrival.date,
                              knownEndTime: false).first {
      nextBounds = DatePrediction(p.leftEnd, window: 15 * 60.0, confidence: p.probability)
    }
    // went with using an extrat nextFromMarkov over using getDeparture anymore
    // this whole allNext loop struction should be consolidated with getNext

    // Make the next state bounds
    let nextStateBounds: Bounds = .future(start: prediction.arrival, end: nextBounds)

    // Finally, make the next state
    return PlaceContextState(bounds: nextStateBounds,
                             confidence: fromState.confidence * prediction.probability,
                             place: nextPlace)
  }

}
