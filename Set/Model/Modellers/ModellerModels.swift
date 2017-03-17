import Foundation

//public struct MarkovPrediction {
//  let leftId: String
//  let rightId: String
//  let duration: TimeInterval
//  let transitionDuration: TimeInterval
//  let probability: Double
//  let normalization: Double
//  let leftEnd: Date
//
//  init(leftId: String,
//       rightId: String,
//       duration: TimeInterval,
//       transitionDuration: TimeInterval,
//       probability: Double,
//       normalization: Double,
//       leftEnd: Date) {
//    self.leftId = leftId
//    self.rightId = rightId
//    self.duration = duration
//    self.transitionDuration = transitionDuration
//    self.probability = probability
//    self.normalization = normalization
//    self.leftEnd = leftEnd
//  }
//}
// TODO. this should just be made to match the above
public struct MarkovPrediction {
  let leftId: String?
  let rightId: String
  let arrival: SetTimePrediction
  let probability: Double
  let leftEnd: Date

  init(leftId: String? = nil, rightId: String, arrival: SetTimePrediction, probability: Double, leftEnd: Date) {
    self.leftId = leftId
    self.rightId = rightId
    self.arrival = arrival
    self.probability = probability
    self.leftEnd = leftEnd
  }
}
