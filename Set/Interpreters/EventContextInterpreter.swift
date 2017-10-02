import Foundation

internal final class EventContextInterpreter: FeatureInterpreter {
  typealias T = EventPrediction
  typealias V = String
  typealias I = (String, FeatureCollection) // This will get nicer in Swift 4

  let state: Variable<(EventPrediction, Feature)?> = Variable(nil)
  var tickId: String?

  let name = "eventPrediction"
  let header: [String] = Date.header + PartOfDayFeature.Value.header

  let event: Variable<String?> = Variable(nil)
  private var collection: [String: [[Double]]]
  private let mask: [[Int]] = [
    [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0],
    [1, 1, 1, 1]
  ]
  private let tracking: Int = 5

  lazy private(set) var contextData: Observable<EventContextData> = self.latestContextData
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
    .share()
  private let latestContextData: Variable<EventContextData?> = Variable(nil)

  init(contextData: EventContextData?) {
    collection = contextData.map { $0.contexts ?? [:] } ?? [:]
  }

  func initialize(with featureState: FeatureState, disposedBy: DisposeBag) {
    input(event.asObservable(),
          withFeatures:
          featureState.currentTime.feature(),
          featureState.partOfDay.feature(),
          disposedBy: disposedBy)
  }

  func interpret(input: String, output: [Double]) -> (EventPrediction?, String?) {
    var vectors = (collection[input] ?? [])
    vectors.append(output)
    collection[input] = vectors.count <= tracking ? vectors : Array(vectors.dropFirst())

    var matches: [String] = []
    for (key, value) in collection {
      if value.contains(where: { $0.map { Int($0) }.elementsEqual(output.map { Int($0) }) }) {
        matches.append(key)
      }
    }

    latestContextData.value = EventContextData(name: "event_context", contexts: collection, version: version)

    return (
      EventPrediction(events: matches, confidence: 1.0),
      input
    )
  }

  func getVector(collection: FeatureCollection) -> [Double]? {
    return collection.getVector(mask: mask)
  }

  func add(event: String) {
    self.event.value = event
  }
}
