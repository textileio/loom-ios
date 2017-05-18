import Foundation

struct PlaceFeature: Feature {

  let id: String
  let known: Int
  let timestamp: TimeInterval

  init(_ feature: Feature? = nil) {

    // Get the current state
    let currentState = SetSDK.instance.checkOutIn.getCurrent()

    // Add the current place id and whether or not known
    if let unknown = currentState.uncertain,
      let id = unknown.id,
      let place = SetSDK.instance.placesSketch.find(byId: id) {
      self.timestamp = place.lastUpdate.timeIntervalSince1970
      self.id = id
      self.known = 0
    } else if let known = currentState.lastKnown,
      let id = known.id,
      let place = SetSDK.instance.placesSketch.find(byId: id) {
      self.timestamp = place.lastUpdate.timeIntervalSince1970
      self.id = id
      self.known = 1
    } else {
      self.timestamp = 0.0
      self.id = ""
      self.known = 0
    }
  }

  func toVector() -> [Any] {
    return [id, known, timestamp]
  }

}
