import Foundation

import Foundation

// Categorical feature and numeric score that encodes if a phone is charged at a consistent time of the day
// TODO: This is just an evaluation for the circular histogram sketch manager: may not really be a useful feature in practice!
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
    guard let place = input.place,
          let histogram = source.find(byAssociation: place.id) else {
      return nil
    }

    // Convert input date to seconds from midnight
    let value: Double = source.valueOf(input.date)
    let meanResultantLength = histogram.resultantLength() ?? 1.0

    let state: ConsistencyScore = ConsistencyScore(score: meanResultantLength)
    let vector: [Double] = state.state.encode()

    return (state, toFeature(vector, date: input.date, association: place.id))
  }
}
