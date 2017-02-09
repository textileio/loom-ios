import Foundation
import Sketches

/// Used for the return type of Markov.next()
public struct UnknownNext {
  let leftId: String
  let rightId: String
  let duration: Double
  let probability: Double
  let peakRightId: String
  let peakDuration: Double
  let peakProbability: Double
  let normalization: Double
  
  init(leftId: String, rightId: String, duration: Double, probability: Double, normalization: Double, peakRightId: String? = nil, peakDuration: Double? = nil, peakProbability: Double? = nil) {
    self.leftId = leftId
    self.rightId = rightId
    self.duration = duration
    self.probability = probability
    self.peakRightId = peakRightId ?? rightId
    self.peakDuration = peakDuration ?? duration
    self.peakProbability = peakProbability ?? probability
    self.normalization = normalization
  }
}

struct FromUnknown {
  private var places: Places
  private var transitions: Transitions
  private var durations: Durations
  
  init(places: Places, transitions: Transitions, durations: Durations) {
    self.places = places
    self.transitions = transitions
    self.durations = durations
  }
  
  func next(leftId: String) /* Should return -> MarkovNext */ {
    if let place = places.find(byId: leftId) {
      /* This should also be filtered by some max distance */
      let neighborhood = places.getKNN(10, toPoint: place.median)
      for neighbor in neighborhood {
        for transition in transitions.queryFrom(leftId: neighbor.id) {
//          blah blah
        }
      }
    }
  }
}
