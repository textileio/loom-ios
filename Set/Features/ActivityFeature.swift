import Foundation
import RxSwift

/// 1-hot encoded ActivityType
internal class ActivityFeature: FeatureProducer {
  typealias E = ActivityType

  let state: Variable<ActivityType?> = Variable(nil)
  let input: Variable<Dwell?> = Variable(nil)
  let output: Variable<Feature?> = Variable(nil)

  var name = "activity"
  var header = ActivityType.header

  func produce(atDate date: Date = now) -> (ActivityType, Feature)? {
    guard
      let latestRecord = SetSDK.instance.configuration.activityRecordProvider.activityRecords.last
      else { return nil }
    let vector = latestRecord.activity.encode()
    return (
      latestRecord.activity,
      Feature(name: name, created: now, header: header, vector: vector, version: version)
    )
  }

}
