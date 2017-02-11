import Foundation

public struct MarkovPrediction {
  let leftId: String
  let rightId: String
  let duration: Double
  let probability: Double
  let peakRightId: String
  let peakDuration: Double
  let peakProbability: Double
  let normalization: Double

  init(leftId: String, rightId: String, duration: TimeInterval, probability: Double, normalization: Double, peakRightId: String? = nil, peakDuration: Double? = nil, peakProbability: Double? = nil) {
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
