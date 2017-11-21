import Foundation
import CoreLocation

public extension SetSDK {
  /**
   Predict the immediate destination of the user when they embark on a new trip.
   - parameter from: a CLLocationCoordinate2D for the starting location.
   - parameter atTime: a Date for the starting time of the trip
   - parameter minDistance: (Optional) meters to closest possible destination in response
   - parameter maxDistance: (Optional) meters to most distant possible destination in response
   - parameter depth: (Optional) number of possible destinations to return (default: 3)
   - returns: Array<TripContextState> ordered by their a ranked likelihood
   Example:
   let nextDestinations = SetSDK.getDestination(from: currentLocation, atTime: now)
   */
  public static func getDestination(from: CLLocationCoordinate2D, atTime: Date? = nil, minDistance: Double? = nil, maxDistance: Double? = 50000, depth: Int = 3) -> [TripContextState]? {
    guard SetSDK.instance.state == .running else { return [] }
    let time = atTime == nil ? now : atTime!
    let set = SetSDK.instance
    var predictions = set.allNextFromMarkovPoint(location: from,
                                                 time: time,
                                                 knownEndTime: true,
                                                 forcePrediction: false,
                                                 minDistanceInMeters: minDistance,
                                                 maxDistanceInMeters: maxDistance)
    var results = [TripContextState]()
    for i in 0..<predictions.count {
      let best = predictions[i]
      if let existingSketchPlace = set.clustersSketch.find(byId: best.rightId) {
        var startLabel: String? = nil
        var nextLabel: String? = nil
        if let home = set.getNamedPlace(type: .home).first {
          if best.leftId == home.id {
            startLabel = home.labels.first
          } else if best.rightId == home.id {
            nextLabel = home.labels.first
          }
        }
        let works = set.getNamedPlace(type: .work)
        if let left = best.leftId, startLabel == nil && works.map({ $0.id }).contains(left) {
          startLabel = works.first?.labels.first
        }
        if nextLabel == nil && works.map({ $0.id }).contains(best.rightId) {
          nextLabel = works.first?.labels.first
        }

        var startLabels: [String] = []
        if let startLabel = startLabel {
          startLabels = [startLabel]
        }
        let startPlace = Place(id: best.leftId!, location: from, labels: startLabels)
        var nextLabels: [String] = []
        if let nextLabel = nextLabel {
          nextLabels = [nextLabel]
        }
        let nextPlace = Place(id: existingSketchPlace.id,
                              location: CLLocationCoordinate2D(latitude: existingSketchPlace.median[1],
                                                               longitude: existingSketchPlace.median[0]),
                              labels: nextLabels)

        let tripId = set.transitionsSketch.getId(leftId: best.leftId!, rightId: existingSketchPlace.id)
        let trip = Trip(id: tripId, start: startPlace, end: nextPlace, distance: 0, mode: .unknown)
        let state = TripContextState(bounds: .current(start: time, end: best.arrival), confidence: best.probability, trip: trip)
        results.append(state)
        // limits the options we send back
        if results.count == depth {
          return results
        }
      }
      // if there are any from here, send them
      if results.count > 0 {
        return results
      }
    }
    return nil
  }

}
