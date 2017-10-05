import Foundation

internal protocol TripSummarizable {
  var summary: TripSummary { get }
}

internal struct TripSummary {
  let leftId: String
  let dwellDuration: Double?
  let dwellEndTimestamp: Date?
  let dwellBeginTimestamp: Date?
  let rightId: String
  let rightStart: Date
  let tripDuration: TimeInterval
}

internal protocol DwellSummarizable {
  var summary: DwellSummary { get }
}

internal struct DwellSummary {
  let beginTimestamp: Date
  let placeId: String
  let endTimestamp: Date
  var duration: TimeInterval
}
