import Foundation

public extension SetSDK {

  public static func track(event: String, date: Date = now) {
    guard
      !SetSDK.internalEvents.contains(event),
      SetSDK.instance.eventContextPrediction != nil // ensures that SDK has launched
    else { return }

    SetSDK.instance.eventContextPrediction.add(event: event)
    SetSDK.instance.customEventsSketch.add(event: event, date: date)
  }

  public static func stats(event: String) -> EventStats {
    guard
      let eventData = SetSDK.instance.customEventsSketch.find(byEventName: event),
      let last = eventData.bins.map({$0.center}).max(),
      let first = eventData.bins.map({$0.center}).min()
    else {
      return EventStats(label: event)
    }
    return EventStats(
      label: event,
      total: eventData.bins.count,
      first: Date(timeIntervalSince1970: TimeInterval(first)),
      last: Date(timeIntervalSince1970: TimeInterval(last))
    )
  }

}
