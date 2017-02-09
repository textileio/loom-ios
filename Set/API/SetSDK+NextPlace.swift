import Foundation
import CoreLocation

public extension SetSDK {

  public func getNextPlace() -> (place: SetPlacePrediction?, timestamp: Date) {
    var placePrediction: SetPlacePrediction?

    if let lastKnownState = checkOutIn.lastKnownState.value,
      let lastKnownPlace = placesSketch.places.filter({$0.id == lastKnownState.id}).first {
      var likelyDuration = lastKnownState.duration

      // This method should be improved when point data allows us to check a user out of a State
      // Right now, the best method is just to see if we have information very recently
      // and if so, assume that means the user is still there
      // Filter by 5 minutes
      if lastKnownState.end.timeIntervalSinceNow < 60 * 5.0 {
        if let endPrediction = getDeparture(fromState: lastKnownState, withWindow: 300.0) {
          likelyDuration = endPrediction.date.timeIntervalSince1970 - lastKnownState.start.timeIntervalSince1970
        }
      } else {

        // We have never been to the current place before...
        // TODO: Sample other similar places to find the probable duration
      }

      let prediction = Markov(transitions: transitionsSketch, durations: durationsSketch)
        .next(leftId: lastKnownPlace.id, duration: likelyDuration, extendableDuration: false)

      if let sketchPlace = placesSketch.places.filter({$0.id == prediction.rightId}).first {
        let place = SetPlace(location: CLLocationCoordinate2D(latitude: sketchPlace.median[1],
                                                              longitude: sketchPlace.median[0]))
        placePrediction = SetPlacePrediction(place,
                                             confidence: prediction.probability / prediction.normalization)
      }
    }

    return (placePrediction, Date())
  }

  public func getAllNextPlaces() -> (places: [SetPlacePrediction], timestamp: Date) {
    var placePredictions: [SetPlacePrediction] = []

    if let lastKnownState = checkOutIn.lastKnownState.value,
      let lastKnownPlace = placesSketch.places.filter({$0.id == lastKnownState.id}).first {
      var likelyDuration = lastKnownState.duration

      // This method should be improved when point data allows us to check a user out of a State
      // Right now, the best method is just to see if we have information very recently
      // and if so, assume that means the user is still there
      // Filter by 5 minutes
      if lastKnownState.end.timeIntervalSinceNow < 60 * 5.0 {
        if let endPrediction = getDeparture(fromState: lastKnownState, withWindow: 300.0) {
          likelyDuration = endPrediction.date.timeIntervalSince1970 - lastKnownState.start.timeIntervalSince1970
        }
      } else {

        // We have never been to the current place before...
        // TODO: Sample other similar places to find the probable duration
      }

      let predictions = Markov(transitions: transitionsSketch, durations: durationsSketch)
        .allNext(leftId: lastKnownPlace.id, duration: likelyDuration)

      for prediction in predictions {
        if let sketchPlace = placesSketch.places.filter({$0.id == prediction.rightId}).first {
          let place = SetPlace(location: CLLocationCoordinate2D(latitude: sketchPlace.median[1],
                                                                longitude: sketchPlace.median[0]))
          placePredictions.append(SetPlacePrediction(place,
                                                     confidence: prediction.probability / prediction.normalization))
        }
      }
    }

    return (placePredictions, Date())
  }

}
