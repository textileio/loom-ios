import Foundation

/// Used for the argument type of Occurrences.add()
internal struct OccurrencesInput {
  let id: String
  let date: Date
  let type: Histogram.ContainerType

  init(id: String, date: Date, type: Histogram.ContainerType) {
    self.id = id
    self.date = date
    self.type = type
  }
}

internal enum OccurrencesBasis {
  case day
  case week
  case weekday
}

private func getSecondOfWeek(fromDate date: Date, inTimeZone timeZone: TimeZone) -> Double {
  var cal = Calendar(identifier: .gregorian)
  cal.timeZone = timeZone
  let components = cal.dateComponents([.yearForWeekOfYear, .weekOfYear], from: date)
  let beginningOfWeek = cal.date(from: components)!
  return date.timeIntervalSince(beginningOfWeek)
}

private func getSecondOfDay(fromDate date: Date, inTimeZone timeZone: TimeZone) -> Double {
  var calendar = Calendar(identifier: .gregorian)
  calendar.timeZone = timeZone
  let beginningOfDay = calendar.startOfDay(for: date)
  return date.timeIntervalSince(beginningOfDay)
}

private func getWeekday(fromDate date: Date, inTimeZone timeZone: TimeZone) -> Double {
  var calendar = Calendar(identifier: .gregorian)
  calendar.timeZone = timeZone
  let weekday = calendar.component(.weekday, from: date)
  return Double(weekday)
}

/// Sketch of occurence histograms for each places
internal final class Occurrences: Histograms {
  typealias T = OccurrencesInput
  typealias C = Histogram
  typealias CC = Bin

  /// Optional DAO
  let realmMapper: RealmMapper?

  /// Container type
  let type: Histogram.ContainerType

  /// Duration basis
  let basis: OccurrencesBasis

  /// Collection of occurence histograms
  var histograms: Set<Histogram> = []

  /**
   Initializes a new collection of occurence histograms.

   - Parameters:
   - histograms: A set of histograms to seed with
   - basis: The time span within which all occurrences should be measured.

   - Returns: A sketch of occurrences histograms.
   */
  init(realmMapper: RealmMapper? = nil, type: Histogram.ContainerType, basis: OccurrencesBasis = .week) {
    self.realmMapper = realmMapper
    self.type = type
    self.basis = basis
    let histograms = realmMapper?.realm.objects(RealmHistogram.self)
      .filter("type == %@", type.rawValue)
      .map { Histogram(persisted: $0)} ?? []
    self.histograms = Set(histograms)
  }

  /**
   Adds an input to the sketch.

   - Parameters:
   - input: OccurrencesInput

   - Returns: A tuple containing histogram sketch update and bin sketch update.
   */
  func add(_ input: OccurrencesInput) {
    guard input.type == type else {
      return
    }
    var update = SketchUpdate<Histogram>()
    var binUpdates = SketchUpdate<Bin>()

    let histogram: Histogram
    if let h = find(byAssociation: input.id) {
      histogram = h
      update.changed.insert(histogram)
    } else {
      // for our day of the week histogram, we force it to just be a histogram
      let isGrowable = basis == .weekday ? false : true
      let kmax = basis == .weekday ? 7 : 48
      histogram = Histogram(association: input.id, kmax: kmax, isGrowable: isGrowable, type: input.type)
      histogram.timeZone = TimeZone.current
      histograms.insert(histogram)
      update.added.insert(histogram)
    }
    binUpdates = histogram.add(valueOf(input.date, inTimeZone: histogram.timeZone))

    realmMapper?.write((update.distinct(), binUpdates.distinct()))
  }

  func valueOf(_ date: Date, inTimeZone timeZone: TimeZone) -> Double {
    switch basis {
    case .day:
      return getSecondOfDay(fromDate: date, inTimeZone: timeZone)
    case .weekday:
      return getWeekday(fromDate: date, inTimeZone: timeZone)
    default:
      return getSecondOfWeek(fromDate: date, inTimeZone: timeZone)
    }
  }
}
