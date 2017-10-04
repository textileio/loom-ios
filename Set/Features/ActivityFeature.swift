import Foundation

/// 1-hot encoded ActivityType
internal final class ActivityFeature: FeatureProducer {
  typealias T = ActivityType
  let source: ActivityRecordProvider

  let state: Variable<(ActivityType, Feature)?> = Variable(nil)
  var tickId: String?

  let name = "activity"
  let header = ActivityType.header

  init(source: ActivityRecordProvider) {
    self.source = source
  }

  func produce(input: FeatureProducerInput) -> (ActivityType, Feature)? {
    // TODO: Grabbing latest activity records doesn't seem to work, forcing a query won't
    // work either since that method is async
    guard let latestRecord = source.activityRecords.last else {
      return nil
    }
    let vector: [Double] = latestRecord.activity.encode()

    return (
      latestRecord.activity,
      toFeature(vector, date: input.date)
    )
  }

}
