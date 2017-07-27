import Foundation

// TODO. this should just be made to match the above ???????
public struct MarkovPrediction {
  let leftId: String?
  let rightId: String
  let arrival: DatePrediction
  let probability: Double
  let leftEnd: Date

  init(leftId: String? = nil, rightId: String, arrival: DatePrediction, probability: Double, leftEnd: Date) {
    self.leftId = leftId
    self.rightId = rightId
    self.arrival = arrival
    self.probability = probability
    self.leftEnd = leftEnd
  }
}
