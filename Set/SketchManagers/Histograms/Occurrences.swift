import Foundation
import RxSwift

/// Used for the argument type of Occurrences.add()
struct OccurrencesInput {
  let id: String
  let date: Date
  // The Seconds offset from GMT, used for converting to and from the X axis based on Place localtime
  let offset: Int
  let type: Histogram.ContainerType

  init(id: String, date: Date, offset: Int, type: Histogram.ContainerType) {
    self.id = id
    self.date = date
    self.offset = offset
    self.type = type
  }
}

enum OccurrencesBasis {
  case day
  case week
  case weekday
}

private func getSecondOfWeek(_ fromDate: Date, withOffset offset: Int) -> Double {
  let interval = fromDate.timeIntervalSince1970
  var calendar = Calendar.current
  calendar.timeZone = TimeZone(secondsFromGMT: offset)!
  let startOfWeek = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear,
                                                                 .weekOfYear],
                                                                from: fromDate))?.timeIntervalSince1970
  return interval - (startOfWeek ?? 0)
}

private func getSecondOfDay(_ fromDate: Date, withOffset offset: Int) -> Double {
  var calendar = Calendar.current
  calendar.timeZone = TimeZone(secondsFromGMT: offset)!
  let start = calendar.startOfDay(for: fromDate)
  return fromDate.timeIntervalSince(start)
}

private func getWeekday(_ fromDate: Date, withOffset offset: Int) -> Double {
  var calendar = Calendar.current
  calendar.timeZone = TimeZone(secondsFromGMT: offset)!
  let weekday = calendar.component(.weekday, from: fromDate)
  return Double(weekday)
}

/// Sketch of occurence histograms for each places
class Occurrences: Histograms {
  /// Collection of occurence histograms
  var histograms: Set<Histogram>
  var basis: OccurrencesBasis

  /**
   Initializes a new collection of occurence histograms.

   - Parameters:
   - histograms: A set of histograms to seed with

   - Returns: A sketch of occurence histograms.
   */
  init(histograms: Set<Histogram> = [], basis: OccurrencesBasis = .week) {
    self.histograms = histograms
    self.basis = basis
  }

  /**
   Adds an input to the sketch.

   - Parameters:
   - input: OccurrencesInput

   - Returns: A tuple containing histogram sketch update and bin sketch update.
   */
  func add(_ input: OccurrencesInput) -> (SketchUpdate<Histogram>, SketchUpdate<Bin>) {
    var update = SketchUpdate<Histogram>()
    var binUpdates = SketchUpdate<Bin>()

    if let histogram = find(byAssociation: input.id) {
      update.changed.insert(histogram)
      histogram.offset = input.offset
      binUpdates = histogram.add(valueOf(input.date, withOffset: input.offset))
    } else {
      var isGrowable = true
      var kmax = 48
      if basis == .weekday {
        // for our day of the week histogram, we force it to just be a histogram
        kmax = 7
        isGrowable = false
      }
      let histogram = Histogram(association: input.id, kmax: kmax, isGrowable: isGrowable, type: input.type)
      histograms.insert(histogram)
      update.added.insert(histogram)
      histogram.offset = input.offset
      binUpdates = histogram.add(valueOf(input.date, withOffset: input.offset))
    }

    return (update.distinct(), binUpdates.distinct())
  }

  func valueOf(_ date: Date, withOffset offset: Int) -> Double {
    switch basis {
    case .day:
      return getSecondOfDay(date, withOffset: offset)
    case .weekday:
      return getWeekday(date, withOffset: offset)
    default:
      return getSecondOfWeek(date, withOffset: offset)
    }
  }
}
