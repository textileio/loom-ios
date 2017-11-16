import Foundation

/// 1-hot encoded ActivityType
internal final class ActivityFeature: FeatureProducer {
  typealias T = ActivityType

  let state: Variable<(ActivityType, Feature)?> = Variable(nil)

  let name = "activity"
  let header = ActivityType.header

  func produce(input: FeatureProducerInput) -> (ActivityType, Feature)? {
    guard let type = input.activityType else {
      return nil
    }
    let vector: [Double] = type.encode()

    return (
      type,
      toFeature(vector, date: input.date)
    )
  }
}
