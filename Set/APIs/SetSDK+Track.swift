import Foundation

public extension SetSDK {

  public static func track(event: String, date: Date = now) {
    let set = SetSDK.instance
    guard !SetSDK.internalEvents.contains(event) else { return }
    // Training should come before adding so that the event is triggered _after_ it is added to the predictor/sketch
    set.eventContextPrediction.add(eventName: event)
    set.customEventsSketch.add(event: event, date: date)
  }

}
