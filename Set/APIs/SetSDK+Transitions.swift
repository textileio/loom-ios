import Foundation
import CoreLocation
import Sketches

public extension SetSDK {


  public func getLatestTrips(withDepth depth: Int = 1) -> Array<SetTrip> {
    var results = Array<SetTrip>()
    // tracks seen trips, so we use the .value as the transition time only for the first one, 
    // the rest we use .between (the mean time)
    var seenTrips = Set<String>()
    for transition in transitionsSketch.getLatest(withDepth: depth) {
      if let leftPlace = placesSketch.find(byId: transition.leftId), let rightPlace = placesSketch.find(byId: transition.rightId) {
        var leftLabel = ""
        var rightLabel = ""
        if let home = getHome() {
          if home.id == leftPlace.id {
            leftLabel = "Home"
          } else if home.id == rightPlace.id {
            rightLabel = "Home"
          }
        }
        let leftSetPlace = SetPlace(id: leftPlace.id,
                                 location: CLLocationCoordinate2D(
                                  latitude: leftPlace.median[1],
                                  longitude: leftPlace.median[0]),
                                 label: leftLabel)
        let rightSetPlace = SetPlace(id: rightPlace.id,
                                 location: CLLocationCoordinate2D(
                                  latitude: rightPlace.median[1],
                                  longitude: rightPlace.median[0]),
                                 label: rightLabel)

        var transitionTime = transition.value
        if seenTrips.contains(transition.id) {
          transitionTime = transition.between
        }
        let endTime = transition.lastObserved
        let startTime = endTime.addingTimeInterval(-1 * transitionTime)
        results.append(SetTrip(id: transition.id, start: leftSetPlace, startTime: startTime, end: rightSetPlace, endTime: endTime, mode: .unknown))
        seenTrips.insert(transition.id)
      }
    }
    return results
  }  
}
