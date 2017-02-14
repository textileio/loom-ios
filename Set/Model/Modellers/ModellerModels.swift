import Foundation

public struct MarkovPrediction {
  let leftId: String
  let rightId: String
  let duration: TimeInterval
  let transitionDuration: TimeInterval
  let probability: Double
  let normalization: Double
  let peakRightId: String
  let peakDuration: TimeInterval
  let peakProbability: Double

  init(leftId: String,
       rightId: String,
       duration: TimeInterval,
       transitionDuration: TimeInterval,
       probability: Double,
       normalization: Double,
       peakRightId: String? = nil,
       peakDuration: TimeInterval? = nil,
       peakProbability: Double? = nil) {
    self.leftId = leftId
    self.rightId = rightId
    self.duration = duration
    self.transitionDuration = transitionDuration
    self.probability = probability
    self.peakRightId = peakRightId ?? rightId
    self.peakDuration = peakDuration ?? duration
    self.peakProbability = peakProbability ?? probability
    self.normalization = normalization
  }
}

public struct FromUnknownPrediction {
  let leftId: String
  let rightId: String
  let arrival: SetTimePrediction
  let probability: Double

  init(leftId: String, rightId: String, arrival: SetTimePrediction, probability: Double) {
    self.leftId = leftId
    self.rightId = rightId
    self.arrival = arrival
    self.probability = probability
  }
}
