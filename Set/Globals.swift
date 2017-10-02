import Foundation
import RxSwift

internal struct Globals {

  static let mainAsyncScheduler = MainScheduler.asyncInstance
  static let backgroundWorkScheduler = ConcurrentDispatchQueueScheduler(queue: DispatchQueue(label: "SetBackgroundWork"))

  static let dateFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.dateStyle = .short
    formatter.timeStyle = .short
    return formatter
  }()

  static let dateIntervalFormatter: DateIntervalFormatter = {
    let dateIntervalFormatter = DateIntervalFormatter()
    dateIntervalFormatter.dateStyle = .short
    dateIntervalFormatter.timeStyle = .short
    return dateIntervalFormatter
  }()

  static let durationFormatter: DateComponentsFormatter = {
    let durationFormatter = DateComponentsFormatter()
    durationFormatter.unitsStyle = .abbreviated
    durationFormatter.allowedUnits = [.day, .hour, .minute]
    durationFormatter.zeroFormattingBehavior = .default
    return durationFormatter
  }()

  static let percentageFormatter: NumberFormatter = {
    let percentageFormatter = NumberFormatter()
    percentageFormatter.numberStyle = .percent
    return percentageFormatter
  }()
}
