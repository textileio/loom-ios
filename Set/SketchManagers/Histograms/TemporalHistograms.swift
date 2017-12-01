import Foundation

// Used for the argument type of TemporalHistograms.add().
// TODO: We use this instead of OccurrencesInput simply because we don't need all the extra info.
// In fact, we don't even really _need_ the id here either (so we could just stick with Date inputs).
internal struct TemporalInput: Codable {
  let id: String
  let date: Date
}

// Used for determining the angular units (and scale) to use for storing Date object in a circular histogram.
internal enum TemporalBasis: String, Codable {
  case day
  case week
  case weekday
}

// Sketch of temporal/circular histograms
internal final class TemporalHistograms: TemporalSketch, Codable {
  typealias T = TemporalInput
  typealias C = CircularHistogram
  typealias CC = CircularBin

  // Time 'span' used to characterize inputs
  let basis: TemporalBasis

  // Collection (dictionary) of temporal/circular histograms
  var histograms: [String: CircularHistogram] = [:]

  // The timezone associated with this set of histograms
  public var timeZone = TimeZone(abbreviation: "UTC")!

  // Initializes a new collection of circular histograms.
  //
  // - Parameters:
  //   - histograms: A dictionary of histograms to seed with
  //   - timeZone: The local timezone to use for computing time offsets
  //   - basis: The time span within which all occurrences should be measured.
  //     This dictates which type of angular unit is used to store date inputs.
  //
  // - Returns: A sketch of temporal/circular histograms.
  init(histograms: [String: CircularHistogram]? = nil, timeZone: TimeZone? = nil, basis: TemporalBasis = .day) {
    self.basis = basis
    self.timeZone = timeZone ?? TimeZone.current
    self.histograms = histograms ?? [:]
  }

  // Adds an input to the sketch.
  //
  // - Parameters:
  //   - input: TemporalInput
  func add(_ input: TemporalInput) {
    let histogram: CircularHistogram
    if let h = find(byAssociation: input.id) {
      histogram = h
    } else {
      // TODO: CircularHistogram's don't currently have the ability to increment maxBins (nor should they probably)
      // TODO: We need to figure out the best maxBins to start with, and perhaps pre-'seed' the histogram with bins.
      let maxBins: Int = (basis == .weekday ? 7 : 64)
      let units: AngularUnits = (basis == .weekday ? .custom(scale: 7) : .seconds)
      histogram = CircularHistogram(maxBins: maxBins, units: units)
      if basis == .weekday { // Pre-seed histogram with 7 days and freeze it.
        histogram.insert(contentsOf: Array(0..<7).map { Double($0) })
        histogram.isAdaptive = false
      }
      histograms[input.id] = histogram
    }
    histogram.insert(item: valueOf(input.date))
  }

  // Convert Date objects to relevant temporal basis
  func valueOf(_ date: Date) -> Double {
    switch basis {
    case .week:
      return getSecondOfWeek(fromDate: date, inTimeZone: timeZone)
    case .weekday:
      return getWeekday(fromDate: date, inTimeZone: timeZone)
    default:
      return getSecondOfDay(fromDate: date, inTimeZone: timeZone)
    }
  }
}
