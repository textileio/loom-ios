import Foundation

// Categorical feature and numeric score that encodes if a phone is charged at a consistent time of the day
internal final class ChargingConsistencyFeature: SketchSketchFeatureProducer {

  typealias T = ConsistencyScore
  typealias S = TemporalHistograms
  let source: TemporalHistograms

  let state: Variable<(ConsistencyScore, Feature)?> = Variable(nil)

  let name = "chargingConsistency"
  let header = ConsistencyScore.header

  init(source: TemporalHistograms) {
    self.source = source
  }

  func produce(input: FeatureProducerInput) -> (ConsistencyScore, Feature)? {
    guard //let batteryState = input.batteryState, // Don't actually need this for now...
          let histogram = source.find(byAssociation: "charging") else {
      return nil
    }

    let meanResultantLength = histogram.resultantLength() ?? 1.0

    let state: ConsistencyScore = ConsistencyScore(score: meanResultantLength)
    let vector: [Double] = state.encode()

    return (state, toFeature(vector, date: input.date, association: "charging"))
  }
}
