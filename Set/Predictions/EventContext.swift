import Foundation
import RxSwift

internal final class EventContextPrediction: Prediction {
  typealias T = EventPrediction
  private let trackingCount: Int = 5 // TODO: Make this configurable
  let version = 1
  private var eventCollection: [String: [FeatureVector]]

  let prediction: Variable<EventPrediction?> = Variable(nil)

  lazy private(set) var eventCollectionData: Observable<EventContextData> = self.latestEventCollectionData
    .asObservable().filter { $0 != nil }.map { $0! }.share()
  private let latestEventCollectionData: Variable<EventContextData?> = Variable(nil)

  init(contextData: EventContextData?) {
    eventCollection = contextData.map { $0.contexts ?? [:] } ?? [:]
  }

  func update() {
//    let set = SetSDK.instance
//    guard let currentTime = set.featureManager.state["current_time"],
//          let partOfDay = set.featureManager.state["part_of_day"]
//      else { return }
//    let vector = currentTime.intVector[0..<19] + [currentTime.intVector[31]] + partOfDay.intVector
    let vector = now.encode(.month, calendar: Calendar.current) +
      now.encode(.weekday, calendar: Calendar.current) +
      now.encode(.hour, calendar: Calendar.current) +
      now.encode(.ampm, calendar: Calendar.current)
    // Feed vector through the store
    var matches: [String] = []
    for (key, value) in eventCollection {
      // Do the actual comparison using ints...
      if value.contains(where: { $0.map { Int($0) } .elementsEqual(vector) }) {
        matches.append(key)
      }
    }
    prediction.value = EventPrediction(events: matches, confidence: 1.0)
  }

  func add(event: String) {
//    let set = SetSDK.instance
//    guard let currentTime = set.featureManager.state["current_time"],
//          let partOfDay = set.featureManager.state["part_of_day"]
//      else { return }
    let vector = now.encode(.month, calendar: Calendar.current) +
      now.encode(.weekday, calendar: Calendar.current) +
      now.encode(.hour, calendar: Calendar.current) +
      now.encode(.ampm, calendar: Calendar.current)
//    let vector = currentTime.intVector[0..<19] + [currentTime.intVector[31]] + partOfDay.intVector

    var vectors = (eventCollection[event] ?? [])
    vectors.append(vector.map { Double($0) })
    eventCollection[event] = vectors.count <= trackingCount ? vectors : Array(vectors.dropFirst())

    latestEventCollectionData.value = EventContextData(name: "event_context", contexts: eventCollection, version: version)
    update()
  }
}
