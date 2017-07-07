import Foundation
import CoreLocation

public extension SetSDK {

  /**
   Predict the immediate destination of the user when they embark on a new trip.
   - parameter fromLocation: a CLLocationCoordinate2D for the starting location.
   - parameter fromTimestamp: a Date for the starting time of the trip
   - parameter duration: a TimeInterval if known
   - parameter minDistanceInMeters: (Optional) meters to closest possible destination in response
   - parameter maxDistanceInMeters: (Optional) meters to most distant possible destination in response
   - parameter withDepth: (Optional) number of possible destinations to return (default: 3)
   - returns: Array<SetState> orderd by their a ranked likelihood
   Example:
   let nextDestinations = SetSDK.getDestination(fromLocation: currentLocation, fromTimestamp: Date())
   */

  public func getDestination(fromLocation location: CLLocationCoordinate2D, fromTimestamp timestamp: Date? = Date(), duration: Double? = nil, minDistanceInMeters: Double? = nil, maxDistanceInMeters: Double? = 50000, withDepth: Int = 3) -> [TripData]? {

    guard let time = timestamp else {
      return nil
    }

    var predictions = allNextFromMarkovPoint(location: location, time: time, knownEndTime: true, forcePrediction: false, minDistanceInMeters: minDistanceInMeters, maxDistanceInMeters: maxDistanceInMeters)

    var results = [TripData]()
    for i in 0..<predictions.count {
      let best = predictions[i]
      if let existingSketchPlace = placesSketch.find(byId: best.rightId) {
        var startLabel: String? = nil
        var nextLabel: String? = nil
        if let home = getNamedPlace(type: .home).first {
          if best.leftId == home.id {
            startLabel = home.label
          } else if best.rightId == home.id {
            nextLabel = home.label
          }
        }
        let works = getNamedPlace(type: .work)
        if let left = best.leftId, startLabel == nil && works.map({ $0.id }).contains(left) {
          startLabel = works.first?.label
        }
        if nextLabel == nil && works.map({ $0.id }).contains(best.rightId) {
          nextLabel = works.first?.label
        }

        let startPlace = SetPlace(id: best.leftId!,
                                  location: location,
                                  label: startLabel)

        let nextPlace = SetPlace(id: existingSketchPlace.id,
                                 location: CLLocationCoordinate2D(
                                  latitude: existingSketchPlace.median[1],
                                  longitude: existingSketchPlace.median[0]),
                                 label: nextLabel)

        let tripId = transitionsSketch.getId(leftId: best.leftId!, rightId: existingSketchPlace.id)

        let trip = SetTrip(id: tripId, start: startPlace, startTime: time, end: nextPlace, endTime: best.arrival.date, mode: .unknown)

        results.append((trip: trip, bounds: .current(start: time, end: best.arrival), confidence: best.probability))
        // limits the options we send back
        if results.count == withDepth {
          return results
        }
      }
      // if there are any from here, send them
      if results.count > 0 {
        return results
      }
    }
    return nil
    /*
    var leftIdFilter: String? = nil
    var startId = "unknown"
    // first, let's see if we are at a known Place
    if let parent = placesSketch.getPlaceForPoint(toPoint: [location.longitude, location.latitude], toleranceInMeters: 100) {
      leftIdFilter = parent.id
      startId = parent.id
      var duration: Double?

      // if we find we're talking about a tracked place, we'll actually use the checkout time to predict where they are headed
      var timeOverride = time
      // If we are at the lastKnown within reasonable timing
      if let lastKnown = checkOutIn.lastKnownState.value, parent.id == lastKnown.id {
        duration = lastKnown.end.timeIntervalSince(lastKnown.start)
        timeOverride = lastKnown.end
      }
      // If not at lastKnown, are we leaving an uncertain within reasonable timing?
      else if let unknown = checkOutIn.uncertainState.value, parent.id == unknown.id {
        duration = unknown.end.timeIntervalSince(unknown.start)
        timeOverride = unknown.end
      }

      // indicates we found we are at a place we've been observing
      // if duration is nil, allNext will not use it in the evaluation
      if let predictions = allNextFromMarkov(leftId: parent.id, duration: duration, time: timeOverride, knownEndTime: true, forcePrediction: true, maxDistanceInMeters: maxDistanceInMeters) {
        // container for results
        var results = [SetState]()
        for i in 0..<predictions.count {
          let best = predictions[i]
          if let existingSketchPlace = placesSketch.find(byId: best.rightId) {
            var startLabel: String? = nil
            var nextLabel: String? = nil
            if let home = getNamedPlace(.home) {
              if parent.id == home.id {
                startLabel = home.label
              } else if best.rightId == home.id {
                nextLabel = home.label
              }
            }

            let startPlace = SetPlace(id: startId,
                                     location: location,
                                     label: startLabel)

            let nextPlace = SetPlace(id: existingSketchPlace.id,
                                     location: CLLocationCoordinate2D(
                                      latitude: existingSketchPlace.median[1],
                                      longitude: existingSketchPlace.median[0]),
                                     label: nextLabel)

            let tripId = transitionsSketch.getId(leftId: parent.id, rightId: existingSketchPlace.id)

            let trip = SetTrip(id: tripId, start: startPlace, startTime: time, end: nextPlace, endTime: best.arrival.date, mode: .unknown)

            results.append( .trip(trip: trip, bounds: .current(start: time, end: best.arrival), confidence: best.probability) )
            // limits the options we send back
            if results.count == withDepth {
              return results
            }
          }
          // if there are any from here, send them
          if results.count > 0 {
            return results
          }
        }
      }

      // otherwise, keep going and we'll just run it as a fromUnknown

    }

    if let predictions = allNextFromPoint(point: location, time: time, knownEndTime: true, maxDistanceInMeters: maxDistanceInMeters, leftId: leftIdFilter) {
      var results = [SetState]()

      for i in 0..<predictions.count {
        let best = predictions[i]
        if let existingSketchPlace = placesSketch.find(byId: best.rightId) {
          let start = SetPlace(id: startId,
                               location: location,
                               label: nil)

          var nextLabel: String? = nil
          if let home = getNamedPlace(.home), best.rightId == home.id {
            nextLabel = home.label
          }

          let next = SetPlace(id: existingSketchPlace.id,
                              location: CLLocationCoordinate2D(
                                latitude: existingSketchPlace.median[1],
                                longitude: existingSketchPlace.median[0]),
                              label: nextLabel)

          let tripId = transitionsSketch.getId(leftId: startId, rightId: existingSketchPlace.id)
          let trip = SetTrip(id: tripId, start: start, startTime: time, end: next, endTime: best.arrival.date, mode: .unknown)

          results.append( .trip(trip: trip, bounds: .current(start: time, end: best.arrival), confidence: best.probability) )

          // limits the options we send back
          if results.count == withDepth {
            return results
          }
        }
        if results.count > 0 {
          return results
        }
      }
    }

    return nil
 */
  }

}
