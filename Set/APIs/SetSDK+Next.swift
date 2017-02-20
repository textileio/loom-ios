import Foundation
import CoreLocation

public extension SetSDK {

  public func printLog(fromState: SetState) {
    //leftId, time, duration,
    var output = [String]()
    let leftId = fromState.id
    let duration = fromState.bounds.duration
    let time = fromState.bounds.rawBounds.end
    output.append(leftId)
    output.append(String(time.timeIntervalSince1970))
    output.append(String(duration))
    // Get values of current place
    var cdf = 0.0
    var pdf = 0.0
    var X = occurrencesSketch.valueOf(time)
    if let hist = occurrencesSketch.find(byAssociation: leftId) {
      cdf = hist.cdf(X)
      pdf = hist.pdf(X)
    }
    output.append(String(cdf))
    output.append(String(pdf))

    cdf = 0.0
    pdf = 0.0
    X = checkInSketch.valueOf(time)
    if let hist = checkInSketch.find(byAssociation: leftId) {
      cdf = hist.cdf(X)
      pdf = hist.pdf(X)
    }
    output.append(String(cdf))
    output.append(String(pdf))

    cdf = 0.0
    pdf = 0.0
    X = checkOutSketch.valueOf(time)
    if let occ = checkOutSketch.find(byAssociation: leftId) {
      cdf = occ.cdf(X)
      pdf = occ.pdf(X)
    }
    output.append(String(cdf))
    output.append(String(pdf))

    let totalMass = placesSketch.places.reduce(0) { $0.0 + $0.1.mass }
    output.append(String(totalMass))
    var massRatio = 0.0
    if let place = placesSketch.find(byId: leftId) {
      massRatio = place.mass / totalMass
    }
    output.append(String(massRatio))
    let transitionCount = transitionsSketch.visitationCountFrom(leftId: leftId)
    output.append(String(transitionCount))

    for place in placesSketch.places {
      if place.id != leftId {
        var line = output
        let rightId = place.id
        line.append(rightId)

        massRatio = place.mass / totalMass
        line.append(String(massRatio))
        var connections = 0
        var durPdf = 0.0
        var durCdf = 0.0
        if let transition = transitionsSketch.getTransition(leftId: leftId, rightId: rightId) {
          connections = transition.count
          if let dur = durationsSketch.find(byAssociation: transition.id) {
            durCdf = dur.cdf(duration)
            durPdf = dur.pdf(duration)
          }
        }
        line.append(String(connections))
        line.append(String(durCdf))
        line.append(String(durPdf))

        cdf = 0.0
        pdf = 0.0
        X = occurrencesSketch.valueOf(time)
        if let hist = occurrencesSketch.find(byAssociation: rightId) {
          cdf = hist.cdf(X)
          pdf = hist.pdf(X)
        }
        line.append(String(cdf))
        line.append(String(pdf))

        cdf = 0.0
        pdf = 0.0
        X = checkInSketch.valueOf(time)
        if let hist = checkInSketch.find(byAssociation: rightId) {
          cdf = hist.cdf(X)
          pdf = hist.pdf(X)
        }
        line.append(String(cdf))
        line.append(String(pdf))

        cdf = 0.0
        pdf = 0.0
        X = checkOutSketch.valueOf(time)
        if let occ = checkOutSketch.find(byAssociation: rightId) {
          cdf = occ.cdf(X)
          pdf = occ.pdf(X)
        }
        line.append(String(cdf))
        line.append(String(pdf))
        print(line.joined(separator: ", "))
      }
    }
  }

  public func getNext(fromState: SetState) -> (state: SetState, timestamp: Date) {
    switch fromState {
    case .unknown:
      return (.unknown, Date())
    default: break
    }
    switch fromState.bounds {
    case .unknown:
      return (.unknown, Date())
    default: break
    }

    // Try to get a prediction from our semi-Markov model
//    let prediction = Markov(places: placesSketch, transitions: transitionsSketch, durations: durationsSketch)
//      .next(leftId: fromState.id, duration: fromState.bounds.duration, extendableDuration: false)

    let prediction = nextFromMarkov(leftId: fromState.id, duration: fromState.bounds.duration, time: fromState.bounds.rawBounds.end)

    // if it is not nil, we are at a known place
    if let prediction = prediction {
      // if it has values in the array, we have a prediction
      if prediction.count > 0 {
        return (getNext(fromState: fromState, withPrediction: prediction[0]), Date())
      }
      // otherwise, we couldn't find a good prediction yet
      return (.unknown, Date())
    }

    // We don't have any prior knowledge about this from state
    // So, we'll use FromUnkown to estimate next arrive at a known state
    return (getNext(fromState: fromState,
                    withPrediction: nextFromUnknown(leftId: fromState.id,
                                                    time: fromState.bounds.rawBounds.end)), Date())
  }

  public func getNext(withDepth depth: SetNextDepth) -> (states: [SetState], timestamp: Date) {
    return getNext(fromState: getNow().state, withDepth: depth)
  }

  public func getNext(fromState: SetState, withDepth depth: SetNextDepth) -> (states: [SetState], timestamp: Date) {
    var nextStates: [SetState] = [getNext(fromState: fromState).state]
    for i in 1...depth.rawValue-1 {
      nextStates.append(getNext(fromState: nextStates[i-1]).state)
    }

    return (nextStates, Date())
  }

  func getNext(fromState: SetState, withPrediction prediction: FromUnknownPrediction?) -> SetState {
    guard let prediction = prediction else {
      return .unknown
    }
    // We have an idea when they'll be at a known state next
    // We just say with no confidence that the next state will start at that time

    // Look up the predicted next place from our existing places
    guard let existingSketchPlace = placesSketch.find(byId: prediction.rightId) else {
      return .unknown
    }
    
    var label: String? = nil
    if let home = getHome(), existingSketchPlace.id == home.id {
      label = home.label
    }
    // Make the next place for the next state
    let nextPlace = SetPlace(id: existingSketchPlace.id,
                             location: CLLocationCoordinate2D(latitude: existingSketchPlace.median[1],
                                                              longitude: existingSketchPlace.median[0]),
                             label: label)

    // Because it's known, we can get a prediction for the end of the next state bounds
    let nextStateBoundsEndPrediction = getDeparture(fromKnownStateId: prediction.rightId,
                                                    withEnd: prediction.arrival.date,
                                                    withDuration: 0.0
                                                  )

    // Make the next state bounds
    let nextStateBounds: SetBounds = .future(start: prediction.arrival,
                                             end: nextStateBoundsEndPrediction)

    // Finally, make the next state
    return .place(place: nextPlace,
                  bounds: nextStateBounds,
                  confidence: fromState.confidence * prediction.probability)
  }

  func getNext(fromState: SetState, withPrediction prediction: MarkovPrediction) -> SetState {

    // Look up the predicted next place from our existing places
    guard let existingSketchPlace = placesSketch.find(byId: prediction.rightId) else {
      return .unknown
    }
    
    var label: String? = nil
    if let home = getHome(), existingSketchPlace.id == home.id {
      label = home.label
    }
    // Make the next place for the next state
    let nextPlace = SetPlace(id: existingSketchPlace.id,
                             location: CLLocationCoordinate2D(latitude: existingSketchPlace.median[1],
                                                              longitude: existingSketchPlace.median[0]),
                             label: label)

    // Get a prediction for the end of the next state bounds
    var nextStateBoundsEndPrediction = getDeparture(fromKnownStateId: nextPlace.id,
                                                    withEnd: fromState.bounds.rawBounds.end + prediction.transitionDuration,
                                                    withDuration: 0.0
                                                  )
    // Make the next state bounds
    var nextStateBounds: SetBounds = .unknown
    switch fromState.bounds {
    case .unknown: break // case is gaurded above, will never be called
    case let .past(_, end):
      nextStateBounds = .future(start: SetTimePrediction(end + prediction.transitionDuration), end: nextStateBoundsEndPrediction)
    case let .current(_, end), let .future(_, end):
      nextStateBoundsEndPrediction.confidence *= end.confidence
      let nextStateBoundsStartPrediction = SetTimePrediction(end.date + prediction.transitionDuration,
                                                             window: end.window,
                                                             confidence: end.confidence)
      nextStateBounds = .future(start: nextStateBoundsStartPrediction, end: nextStateBoundsEndPrediction)
    }

    // Finally, make the next state
    return .place(place: nextPlace,
                  bounds: nextStateBounds,
                  confidence: fromState.confidence * prediction.probability / prediction.normalization)
  }

}
