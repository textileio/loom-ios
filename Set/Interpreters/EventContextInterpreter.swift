import Foundation

internal final class EventContextInterpreter: FeatureInterpreter {
  typealias T = EventPrediction
  typealias V = String

  let state: Variable<(EventPrediction, Feature)?> = Variable(nil)

  let name = "eventPrediction"
  let header: [String] = Date.header + PartOfDayFeature.Value.header

  let realmMapper: RealmMapper
  let featureState: FeatureState

  private var collection: [String: [[Double]]] = [:]
  private let mask: [[Int]] = [
    [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0],
    [1, 1, 1, 1]
  ]
  private let tracking: Int = 5

  init(realmMapper: RealmMapper, featureState: FeatureState) {
    self.realmMapper = realmMapper
    self.featureState = featureState
    let contextData = realmMapper.realm.object(ofType: RealmEventContextData.self,
                                               forPrimaryKey: RealmEventContextData.keyValue).flatMap {
      EventContextData(persisted: $0)
    }
    set(contextData: contextData)
  }

  func set(contextData: EventContextData?) {
    collection = contextData.flatMap { $0.contexts } ?? [:]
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

    let contextData = EventContextData(contexts: collection, version: version)
    realmMapper.write(contextData)

    return (
      EventPrediction(events: matches, confidence: 1.0),
      input
    )
  }

  func getVector(collection: FeatureCollection) -> [Double]? {
    return collection.getVector(mask: mask)
  }

  func add(event: String) {
    update(featureState.currentTime.feature(),
           featureState.partOfDay.feature(),
           withValue: event)
  }
}
