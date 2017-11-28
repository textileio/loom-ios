import Foundation

internal protocol NowProvider {
  static var now: Date { get }
}

internal struct RealTimeNowProvider: NowProvider {
  static var now: Date {
    return Date()
  }
}

internal struct ManualNowProvider: NowProvider {
  static var currentDate = Date()
  static var now: Date {
    return currentDate
  }
}

internal var nowProvider: NowProvider.Type = RealTimeNowProvider.self

internal var now: Date {
  return nowProvider.now
}

internal func getNow() -> Date {
  return now
}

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
