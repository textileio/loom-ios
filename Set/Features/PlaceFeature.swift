//import Foundation
//
//struct PlaceFeature {
//
//  let id: String
//  let known: Float
//  let date: Date
//
//  init(_ feature: Feature? = nil) {
//
//    // Get the current state
//    let currentState = SetSDK.instance.checkOutIn.getCurrent()
//
//    // Add the current place id and whether or not known
//    if let unknown = currentState.uncertain,
//      let id = unknown.id,
//      let place = SetSDK.instance.placesSketch.find(byId: id) {
//      self.date = place.lastUpdate
//      self.id = id
//      self.known = 0
//    } else if let known = currentState.lastKnown,
//      let id = known.id,
//      let place = SetSDK.instance.placesSketch.find(byId: id) {
//      self.date = place.lastUpdate
//      self.id = id
//      self.known = 1.0
//    } else {
//      self.date = Date()
//      self.id = ""
//      self.known = 0.0
//    }
//  }
//
//  func toVector() -> [Float] {
//    return [known]
//  }
//
//}
