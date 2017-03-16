import Foundation
import CoreLocation

public extension SetSDK {

  public func getDestination(fromLocation location: CLLocationCoordinate2D, fromTimestamp timestamp: Date? = Date(), minDistanceInMeters: Double? = nil, maxDistanceInMeters: Double? = 2000) -> SetState? {

    guard let time = timestamp else {
      return nil
    }
    // first, let's see if we are at a known Place
    if let parent = placesSketch.getPlaceForPoint(toPoint: [location.longitude, location.latitude], toleranceInMeters: 50) {
      print("ParentFound", parent.id)
      var duration = 0.0
      // make sure we didn't see the place forever ago
      var gapSinceObserved = DBL_MAX
      // if we find we're talking about a tracked place, we'll actually use the checkout time to predict where they are headed
      var timeOverride = time
      // If we are at the lastKnown within reasonable timing
      if let lastKnown = checkOutIn.lastKnownState.value, parent.id == lastKnown.id {
        duration = lastKnown.end.timeIntervalSince(lastKnown.start)
        gapSinceObserved = time.timeIntervalSince(lastKnown.end)
        timeOverride = lastKnown.end
      }
      // If not at lastKnown, are we leaving an uncertain within reasonable timing?
      else if let unknown = checkOutIn.uncertainState.value, parent.id == unknown.id {
        duration = unknown.end.timeIntervalSince(unknown.start)
        gapSinceObserved = time.timeIntervalSince(unknown.end)
        timeOverride = unknown.end
      }

      // indicates we found we are at a place we've been observing
      if duration > 0 && gapSinceObserved < 60 * 10.0 && 0.0 < gapSinceObserved {
        let predictions = nextFromMarkov(leftId: parent.id, duration: duration, time: timeOverride, knownEndTime: true)
        // fall back to fromUnknown
        if let prediction = predictions, prediction.count > 0, let existingSketchPlace = placesSketch.find(byId: prediction[0].rightId) {
          let best = prediction[0]

          var startLabel: String? = nil
          var nextLabel: String? = nil
          if let home = getHome() {
            if parent.id == home.id {
              startLabel = home.label
            } else if best.rightId == home.id {
              nextLabel = home.label
            }
          }

          let startPlace = SetPlace(id: parent.id,
                                   location: location,
                                   label: startLabel)

          let nextPlace = SetPlace(id: existingSketchPlace.id,
                                   location: CLLocationCoordinate2D(
                                    latitude: existingSketchPlace.median[1],
                                    longitude: existingSketchPlace.median[0]),
                                   label: nextLabel)

          let tripId = transitionsSketch.getId(leftId: parent.id, rightId: existingSketchPlace.id)

          let trip = SetTrip(id: tripId, start: startPlace, startTime: time, end: nextPlace, endTime: time.addingTimeInterval(best.transitionDuration), mode: .unknown)
          let arrival = SetTimePrediction(time.addingTimeInterval(best.transitionDuration), window: best.transitionDuration, confidence: best.probability)
          return .trip(trip: trip, bounds: .current(start: time, end: arrival), confidence: best.probability)

        }
      }

      // otherwise, keep going and we'll just run it as a fromUnknown

    }
    print("NoParentFound")
    let predictions = allNextFromPoint(point: location, time: time, knownEndTime: true) //, maxDistanceInMeters: maxD)
    print(predictions)
    if let prediction = predictions, prediction.count > 0, let existingSketchPlace = placesSketch.find(byId: prediction[0].rightId) {

      let best = prediction[0]

      let start = SetPlace(id: "unknown",
                           location: location,
                           label: nil)

      var nextLabel: String? = nil
      if let home = getHome(), best.rightId == home.id {
        nextLabel = home.label
      }

      let next = SetPlace(id: existingSketchPlace.id,
                          location: CLLocationCoordinate2D(
                            latitude: existingSketchPlace.median[1],
                            longitude: existingSketchPlace.median[0]),
                          label: nextLabel)

      let trip = SetTrip(id: "unknown", start: start, startTime: time, end: next, endTime: best.arrival.date, mode: .unknown)

      return .trip(trip: trip, bounds: .current(start: time, end: best.arrival), confidence: best.probability)

    }

    return nil
  }

}
