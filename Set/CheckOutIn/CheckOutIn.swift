import Foundation
import RxSwift
//import UserNotifications

class SetCheckOutIn {
  private let calendar = Calendar.current
  // how long it takes to be certain of a new state
  let certaintyThreshold = 60 * 5.0 // 5 minutes
  let arrivalThreshold = 60.0 * 2 // 2 minutes
  /// Minimum minutes allowed out of a current state without checkout
  private let maximumStateGapThreshold: Int = 60 * 5 // three hours
  /// Maximum minutes allowed in a transition
  private let maximumStateChangeThreshold: Int = 60 * 3 // three hours
  /// Track the last observed state
  let lastState: Variable<SetTransitionState?> = Variable(nil)
  /// Object that tracks the latest known state
  let lastKnownState: Variable<SetTransitionState?> = Variable(nil)
  /// Uncertain state
  let uncertainState: Variable<SetTransitionState?> = Variable(nil)

  // for storing current state so we can reinit with last state
  let arrivalStatus = Variable<(Bool)>(false)
  lazy private(set) var arrivalStatuses: Observable<(SetBooleanStatus)> = self.arrivalStatus
    .asObservable()
    .map { return SetBooleanStatus(id: "SetArrivalStatus", status: $0) }
    .share()

  private let stateChange = Variable<(SetTransitionState, SetTransitionState)?>(nil)
  lazy private(set) var stateChanges: Observable<(SetTransitionState, SetTransitionState)> = self.stateChange
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
    .share()

  // The following, arrivals and departures are managed independent of transitions
  // Transitions are for internal models and can handle delays for greater certainty
  // arrivals and departures happen closer to real-time
  // public for unit tests only
  let arrival = Variable<SetTransitionState?>(nil)
  lazy private(set) var arrivals: Observable<(SetTransitionState)> = self.arrival
    .asObservable()
    .skip(1) // ensures we don't re-emit an arrival on reboot
    .filter { $0 != nil }
    .map { $0! }
    .share()

  private let departure = Variable<SetTransitionState?>(nil)
  lazy private(set) var departures: Observable<(SetTransitionState)> = self.departure
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
    .share()

  /**
   Initializes a new CheckOutIn manager.

   - Parameters:
   - lastKnownState: the currently stored known SetTransitionState in realm, or none
   - uncertainState: the currently stored uncertain SetTransitionState in realm, or none

   */
  init(lastKnownState: SetTransitionState? = nil, uncertainState: SetTransitionState? = nil, arrivalStatus: Bool = false) {
    if let lastKnown = lastKnownState {
      self.lastKnownState.value = lastKnown.update(type: .known)
    }
    if let lastUncertain = uncertainState {
      self.uncertainState.value = lastUncertain.update(type: .uncertain)
    }

    self.arrivalStatus.value = arrivalStatus

    switch (lastKnownState, uncertainState) {
    case (let known?, let uncertain?):
      if known.end >= uncertain.end {
        self.lastState.value = known
        if arrivalStatus && arrivalThreshold <= known.duration {
          self.arrival.value = known
        } else if arrivalStatus && arrivalThreshold <= uncertain.duration {
          self.arrival.value = uncertain
        }
      } else {
        self.lastState.value = uncertain.update(type: .known)
        if arrivalStatus && arrivalThreshold <= uncertain.duration {
          self.arrival.value = uncertain
        } else if arrivalStatus && arrivalThreshold <= known.duration {
          self.arrival.value = known
        }
      }
    case (let known?, _):
      self.lastState.value = known
      if arrivalStatus && arrivalThreshold <= known.duration {
        self.arrival.value = known
      }
    case (_, let uncertain?):
      self.lastState.value = uncertain.update(type: .known)
      if arrivalStatus && arrivalThreshold <= uncertain.duration {
        self.arrival.value = uncertain.update(type: .known)
      }
    case (_, _):
      break
    }

    if self.arrival.value == nil {
      self.arrival.value = nil // trigger first dummy observable fire
    }
  }

  func latestUpdate() -> Date {
    // one year ago
    var result = Date().addingTimeInterval(-1 * 3600 * 24 * 365.0)
    if let known = lastKnownState.value {
      result = known.end
    }
    if let last = lastState.value {
      result = max(result, last.end)
    }
    return result
  }

  /**
   Sends the record of a State (currently places)

   - Parameters:
   - state: the currently known SetState

   */
  func add(_ newState: SetTransitionState) {
    /*
     lastKnownState: Tracks the last .known place that we have definitely checked into. If we leave but haven't for sure checked out, it will remain
     uncertainState: Tracks the last .known place that we might have checked into. Upon reaching threshold, it will become the lastKnownPlace
     lastState: Tracks whatever the latest value was. It will extend itself (end time) if it was a repeat occurrence of the same place.

     Unlike lastKnownPlace, as soon as a different parentId is seen, it will just move to the latest newState
     This is useful for tracking the internal arrival departure times. For example,
     1. You are Home for 1 hour. lastKnownState=home, uncertainState=nil, newState=home, lastState=home
     2. You leave home (3 minute since home). lastKnownState=home, uncertatinState=nil, newState=.unknown, lastState=.unknown
     A departure from home was triggered though, with that first 1 hour window
     3. You go walk into the Cafe (5 minutes since home). lastKnownState=home, uncertainState=cafe, newState=cafe, lastState=cafe
     4. You wait for your coffee (8min since home, 3min in cafe). lastKnownState=home, uncertainState=cafe, newState=cafe, lastState=cafe
     Arrival threshold triggered, arrival = cafe
     5. You leave the cafe (10 min since home). lastKnownState=home, uncertatinState=cafe, newState=.unknown, lastState=.unknown
     Departure triggered for Cafe. While cafe was never checked into, we captured a departure with a 10 minute window
     by sending the old lastState value (cafe with 10 min) as the departure state
     6. You arrive back to home (11 min since home). lastKnownState=home (duration now 1hr 11min), uncertainState=nil, newState=home, lastState=home
     Arrival triggered for home with new Start time, but the lastKnownState captures the full extended period

     You could imagine in this scenario we might have wanted to capture the Cafe transitions, currently we skip the small ones, so this is just an
     example how this is working. Later we can probably tweak the window sizes a bit by taking more information about motion type etc.
     */

    // To start tracking check out/in we need a last known state, and implicitly a last state
    guard let lastKnown = lastKnownState.value, let lastState = lastState.value else {
      if case .known = newState.type {
        self.lastKnownState.value = newState.update(type: .known)
        self.lastState.value = newState
      }
      return
    }

    switch (lastState.type, newState.type) {

    case (_, .known):

      // update our lastState, if this is the second+ observation
      if newState.id == lastState.id, calendar.dateComponents([.minute], from: lastState.end, to: newState.start).minute! < maximumStateGapThreshold {

        let updatedState = lastState.extend(end: newState.end)
        self.lastState.value = updatedState

        // Update our arrival state if new
        if let latestArrival = arrival.value, latestArrival.id != updatedState.id && arrivalThreshold <= updatedState.duration {
          self.arrival.value = updatedState //known but contains the latest arrival start
          self.arrivalStatus.value = true
        } else if arrival.value == nil  && arrivalThreshold <= updatedState.duration {
          self.arrival.value = updatedState //known but contains the latest arrival start
          self.arrivalStatus.value = true
        }

        // Extend our uncertainState's endtime or just overwrite it if too long between
        if let uncertain = uncertainState.value, uncertain.id == updatedState.id && calendar.dateComponents([.minute], from: uncertain.end, to: updatedState.start).minute! < maximumStateGapThreshold {
          // Extend
          self.uncertainState.value = uncertainState.value?.extend(end: updatedState.end)
        } else {
          // Overwrite
          self.uncertainState.value = updatedState.update(type: .uncertain)
        }

        // Checkin to knownState if uncertain becomes certain.
        if let uncertain = uncertainState.value, certaintyThreshold < uncertain.duration {
          if uncertain.id == lastKnown.id && calendar.dateComponents([.minute], from: lastKnown.end, to: uncertain.start).minute! < maximumStateGapThreshold {
            self.lastKnownState.value = lastKnown.extend(end: uncertain.end)
          } else if uncertain.id == lastKnown.id {
            // self->self transition, right now not tracking these
            self.lastKnownState.value = uncertain.update(type: .known)
          } else {
            // self->new transition, tracking these
            stateChange.value = (lastKnown, uncertain)
            self.lastKnownState.value = uncertain.update(type: .known)
          }
        }
      } else {
        // newState has been seen <2 in a row, so just update lastState with the new value
        self.lastState.value = newState
      }
    case (_, .between):
      // we've seen a non-state, so depart from our arrival 
      if let arrive = arrival.value, arrivalStatus.value {
        if let lastState = self.lastState.value, arrive.id == lastState.id {
          if arrivalThreshold <= newState.end.timeIntervalSince(lastState.end) {
            log(512)
            departure.value = lastState.update(start: arrive.start)
            arrivalStatus.value = false
            arrival.value = nil
          }
        }
        else if let uncertain = self.uncertainState.value, arrive.id == uncertain.id {
          if arrivalThreshold <= newState.end.timeIntervalSince(uncertain.end) {
            log(523)
            departure.value = lastState.update(start: arrive.start)
            arrivalStatus.value = false
            arrival.value = nil
          }
        }
        else if let known = self.lastKnownState.value, arrive.id == known.id {
          if arrivalThreshold <= newState.end.timeIntervalSince(known.end) {
            log(524)
            departure.value = known.update(start: max(arrive.start, known.start))
            arrivalStatus.value = false
            arrival.value = nil
          }
        }
      }
    default:
      print("crap")
    }
  }

  func log(_ code: Int, msg: String? = "") {
    /* Little helper for me because debugging this stuff is getting really hard all in my head */
    if false && code > -10 {
      let dtf = DateFormatter()
      dtf.timeZone = TimeZone.current
      dtf.dateFormat = "HH:mm:ss"
      _ = dtf.string(from: Date())
      //      print(code, msg)
      //      let content = UNMutableNotificationContent()
      //      var messg = String(code) + " " + now
      //      if let msg = msg { messg += " " + msg }
      //      content.body = messg
      //      UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: UUID().uuidString,
      //                                                                   content: content,
      //                                                                   trigger: nil))
    }
  }

  func triggerDeparture() {
    if let currentArrival = arrival.value, arrivalStatus.value {
      if let laststate = lastState.value, laststate.type == .known, arrivalThreshold <= laststate.duration {
        log(61)
        departure.value = laststate
      } else if let uncertain = uncertainState.value, let known = lastKnownState.value, uncertain.end > known.end, arrivalThreshold <= uncertain.duration {
        log(62)
        departure.value = uncertain.update(start: max(currentArrival.start, uncertain.start))
      } else if let uncertain = uncertainState.value, arrivalThreshold <= uncertain.duration {
        log(63)
        departure.value = uncertain.update(start: max(currentArrival.start, uncertain.start))
      } else if let known = lastKnownState.value, arrivalThreshold <= known.duration {
        log(64)
        departure.value = known.update(start: max(currentArrival.start, known.start))
      } else {
        log(65)
        departure.value = currentArrival
      }
      arrival.value = nil
      arrivalStatus.value = false
    }
  }

  func handleMerge(_ merged: (Place, Place)) {

    if let lastKnown = lastKnownState.value, lastKnown.id == merged.1.id {
      lastKnownState.value = lastKnown.update(id: merged.0.id)
      // make sure we weren't tracking two of the same state
      if let uncertain = uncertainState.value, lastKnownState.value?.id == uncertain.id {
        // Calculate the time passed since we left the last known place and returned to there
        let timeGap = calendar.dateComponents([.minute], from: lastKnown.end, to: uncertain.start).minute!
        if timeGap < maximumStateGapThreshold {
          // We weren't gone for long, so just extend the dutation of our last known place
          self.lastKnownState.value = lastKnownState.value?.extend(end: uncertain.end)
        } else {
          self.lastKnownState.value = uncertainState.value?.update(type: .known)
        }
        uncertainState.value = nil
      }
    }

    if let uncertain = uncertainState.value, uncertain.id == merged.1.id {
      uncertainState.value = uncertain.update(id: merged.0.id)
      if let lastKnown = lastKnownState.value, uncertainState.value?.id == lastKnown.id {
        let timeGap = calendar.dateComponents([.minute], from: lastKnown.end, to: uncertain.start).minute!
        if timeGap < maximumStateGapThreshold {
          // We weren't gone for long, so just extend the dutation of our last known place
          self.lastKnownState.value = lastKnown.extend(end: uncertain.end)
        } else {
          self.lastKnownState.value = uncertainState.value?.update(type: .known)
        }
        uncertainState.value = nil
      }
    }

    if lastState.value?.id == merged.1.id {
      lastState.value = lastState.value?.update(id: merged.0.id)
    }

    if let arrived = arrival.value, arrived.id == merged.1.id {
      arrival.value = arrival.value?.update(id: merged.0.id)
    }
  }

  func getCurrent() -> (uncertain: SetTransitionState?, lastKnown: SetTransitionState?) {
    return (uncertainState.value, lastKnownState.value)
  }

  func getLastArrival() -> SetTransitionState? {
    /*
     To find out where our latest state is we first check that
     - We think the user has Arrived someplace
     - Next we update the end time with the most
     up-to-date end time at that known place
     We use arrival.value since it will contain the closest possible
     'start' value over any of the checkin/out related variables, which
     wash over start time when user doesn't checkout
     */

    // Is the user in an "arrival" state
    if let arrivalState = arrival.value, arrivalStatus.value {
      // Try to update the end with the last record seen
      if let lastState = lastState.value, lastState.id == arrivalState.id {
        return arrivalState.extend(end: lastState.end)
        // Otherwise, try it with the last known
      } else if let known = lastKnownState.value, known.id == arrivalState.id {
        return arrivalState.extend(end: known.end)
        // Finally, see if uncertain state has later information
      } else if let uncertain = uncertainState.value, uncertain.id == arrivalState.id {
        return arrivalState.extend(end: uncertain.end)
      }
      // If we are in an arrival with no later info, return it
      return arrivalState
    }
    return nil
  }
}
