import Foundation
import RxSwift

internal final class EventContextPrediction: Prediction {
  typealias T = EventContextDescription

  private let masks: [FeatureVectorMask] = [ // TODO: Make this configurable
    (type: .currentTime, mask: [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0]),
    (type: .partOfDay, mask: [1, 1, 1, 1])
  ]
  private let trackingCount: Int = 5 // TODO: Make this configurable
  let version = 1
  private var eventCollection: [String: [FeatureVector]]

  let prediction: Variable<EventContextDescription?> = Variable(nil)

  lazy private(set) var eventCollectionData: Observable<EventContextData> = self.latestEventCollectionData
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
    .share()
  private let latestEventCollectionData: Variable<EventContextData?> = Variable(nil)

  init(contextData: EventContextData?) {
    eventCollection = contextData.map { $0.contexts ?? [:] } ?? [:]
  }

  /// Generate mask vector from specified column masks array.
  internal func mask() -> [Int] {
    var mask: [Int] = []
    let allTypes = masks.map { ($0.type.rawValue, $0.type.vectorLength) }
    for type in allTypes {
      if let column = masks.first(where: { $0.type.rawValue == type.0 }) {
        guard column.mask.count == type.1 else {
          fatalError("Found mask with incorrect vector size")
        }
        mask += column.mask
      } else {
        mask += [Int](repeating: 1, count: type.1)
      }
    }
    return mask
  }

  func update() {
    guard let collection = SetSDK.instance.featureManager.latestStateCollection.value else { return }
    let vector = collection.toVector(withMask: mask())
    // Feed collection vector through the store
    var matches: [String] = []
    for (key, value) in eventCollection {
      // Do the actual comparison using ints...
      if value.contains(where: { $0.map { Int($0) } .elementsEqual(vector.map { Int($0) }) }) {
        matches.append(key)
      }
    }
    prediction.value = EventContextDescription(eventNames: matches, context: collection)
  }

  func add(eventName: String) {
    guard let collection = SetSDK.instance.featureManager.latestStateCollection.value else { return }
    let vector = collection.toVector(withMask: mask())

    var vectors = (eventCollection[eventName] ?? [])
    vectors.append(vector)
    eventCollection[eventName] = vectors.count <= trackingCount ? vectors : Array(vectors.dropFirst())

    latestEventCollectionData.value = EventContextData(name: "event_context", contexts: eventCollection, version: version)
  }
}
