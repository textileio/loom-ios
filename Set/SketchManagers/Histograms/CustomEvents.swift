import Foundation
import RxSwift

/// Used for the argument type of Occurrences.add()
struct CustomEventInput {
  let id: String
  let date: Date
  let type: Histogram.ContainerType

  init(id: String, date: Date) {
    self.id = id
    self.date = date
    self.type = Histogram.ContainerType.customevents
  }
}

/// Sketch of occurence histograms for each places
class CustomEvents: Histograms {
  /// Collection of occurence histograms
  var histograms: Set<Histogram>

  var latestHistBins = Variable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)?>(nil)

  lazy private(set) var sketchUpdates: Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> = self.latestHistBins
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }

  /**
   Initializes a new collection of occurence histograms.

   - Parameters:
   - histograms: A set of histograms to seed with

   - Returns: A sketch of occurence histograms.
   */
  init(histograms: Set<Histogram> = []) {
    self.histograms = histograms
  }

  func add(event: ClientEventName, date: Date) {
    // create an eventinput
    let eventInput = CustomEventInput(id: event.id, date: date)
    // add it to our histograms
    self.latestHistBins.value = self.add(eventInput)
  }
  
  /**
   Adds an input to the sketch.

   - Parameters:
   - input: CustomEventInput

   - Returns: A tuple containing histogram sketch update and bin sketch update.
   */
  func add(_ input: CustomEventInput) -> (SketchUpdate<Histogram>, SketchUpdate<Bin>) {
    var update = SketchUpdate<Histogram>()
    var binUpdates = SketchUpdate<Bin>()

    let histogram: Histogram

    if let h = find(byAssociation: input.id) {
      histogram = h
      update.changed.insert(histogram)
    } else {
      // for our day of the week histogram, we force it to just be a histogram
      histogram = Histogram(association: input.id, kmax: 100000, isGrowable: false, type: input.type)
      histogram.timeZone = TimeZone.current
      histograms.insert(histogram)
      update.added.insert(histogram)
    }

    binUpdates = histogram.add(valueOf(input.date))

    return (update.distinct(), binUpdates.distinct())
  }

  func valueOf(_ date: Date) -> Double {
    return date.timeIntervalSince1970
  }

  func find(byEventName name: ClientEventName) -> Histogram? {
    return self.find(byAssociation: name.id)
  }
}
