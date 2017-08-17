import Foundation
import RxSwift

protocol TripSummarizable {
  var summary: TripSummary { get }
}

struct TripSummary {
  let leftId: String
  let dwellDuration: Double?
  let dwellEndTimestamp: Date?
  let dwellBeginTimestamp: Date?
  let rightId: String
  let rightStart: Date
  let tripDuration: TimeInterval
}

protocol DwellSummarizable {
  var summary: DwellSummary { get }
}

struct DwellSummary {
  let beginTimestamp: Date
  let placeId: String
  let endTimestamp: Date
  var duration: TimeInterval
}
