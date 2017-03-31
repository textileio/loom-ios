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


private func getSecondOfWeek(_ date: Date, withOffset offset: Int) -> Double {
  let date = date.addingTimeInterval(TimeInterval(offset))
  let interval = date.timeIntervalSince1970
  let calendar = Calendar.current
  let startOfWeek = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear,
                                                                 .weekOfYear],
                                                                from: date))?.timeIntervalSince1970
  return interval - (startOfWeek ?? 0)
}

private func getDateFromSecondOfWeek(_ seconds: Double, forWeekOfDate date: Date) -> Date {
  let calendar = Calendar.current
  let start = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear,
                                                           .weekOfYear],
                                                          from: date))!
  return calendar.date(byAdding: .second, value: Int(seconds), to: start)!
}

private func getSecondOfDay(_ date: Date, withOffset offset: Int) -> Double {
  let date = date.addingTimeInterval(TimeInterval(offset))
  let calendar = Calendar.current
  let start = calendar.startOfDay(for: date)
  return date.timeIntervalSince(start)
}

private func getDateFromSecondOfDay(_ seconds: Double, forDayOfDate date: Date) -> Date {
  let calendar = Calendar.current
  let start = calendar.startOfDay(for: date)
  return calendar.date(byAdding: .second, value: Int(seconds), to: start)!
}

private func getWeekday(_ date: Date, withOffset offset: Int) -> Double {
  let date = date.addingTimeInterval(TimeInterval(offset))
  let weekday = Calendar.current.component(.weekday, from: date)
  return Double(weekday)
}

private func getDateFromWeekday(_ weekday: Double, forDayOfDate date: Date) -> Date {
  let calendar = Calendar.current
  let start = calendar.startOfDay(for: date)
  let basis = Calendar.current.component(.weekday, from: date)
  let diff = Int(weekday) - basis
  return calendar.date(byAdding: .day, value: diff, to: start)!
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
      let histogram = Histogram(association: input.id, type: input.type)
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
  
//  func valueTo(_ value: Double, date: Date) -> Date {
//    switch basis {
//    case .day:
//      return getDateFromSecondOfDay(value, forDayOfDate: date)
//    case .weekday:
//      return getDateFromWeekday(value, forDayOfDate: date)
//    default:
//      return getDateFromSecondOfWeek(value, forWeekOfDate: date)
//    }
//  }
}
