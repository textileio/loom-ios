import Foundation

public struct MarkovPrediction {
  let leftId: String
  let rightId: String
  let duration: TimeInterval
  let transitionDuration: TimeInterval
  let probability: Double
  let normalization: Double
  let leftEnd: Date

  init(leftId: String,
       rightId: String,
       duration: TimeInterval,
       transitionDuration: TimeInterval,
       probability: Double,
       normalization: Double,
       leftEnd: Date) {
    self.leftId = leftId
    self.rightId = rightId
    self.duration = duration
    self.transitionDuration = transitionDuration
    self.probability = probability
    self.normalization = normalization
    self.leftEnd = leftEnd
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
