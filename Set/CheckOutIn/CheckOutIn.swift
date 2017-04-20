import Foundation
import RxSwift
//import UserNotifications

class SetCheckOutIn {
  private let calendar = Calendar.current
  // how long it takes to be certain of a new state
  let certaintyThreshold = 60 * 9.0 // 9 minutes
  let arrivalThreshold = 60.0 * 2 // 2 minutes
  /// Minimum minutes allowed out of a current state without checkout
  private let maximumStateGapThreshold: Int = 60 * 3 // three hours
  /// Maximum minutes allowed in a transition
  private let maximumStateChangeThreshold: Int = 60 * 3 // three hours
  /// Track the last observed state
  var lastState: Variable<SetTransitionState?> = Variable(nil)
  /// Object that tracks the latest known state
  var lastKnownState: Variable<SetTransitionState?> = Variable(nil)
  /// Uncertain state
  var uncertainState: Variable<SetTransitionState?> = Variable(nil)

  // for storing current state so we can reinit with last state
  private let arrivalStatus = Variable<(Bool)>(false)
  lazy private(set) var arrivalStatuses: Observable<(SetBooleanStatus)> = self.arrivalStatus
    .asObservable()
    .map { return SetBooleanStatus(id: "SetArrivalStatus", status: $0) }
    .shareReplay(0)

  private let stateChange = Variable<(SetTransitionState, SetTransitionState)?>(nil)
  lazy private(set) var stateChanges: Observable<(SetTransitionState, SetTransitionState)> = self.stateChange
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
    .shareReplay(0)

  // The following, arrivals and departures are managed independant of transitions
  // Transitions are for internal models and can handle delays for greater centainty
  // arrivals and departures happen closer to real-time
  // public for unit tests only
  let arrival = Variable<SetTransitionState?>(nil)
  lazy private(set) var arrivals: Observable<(SetTransitionState)> = self.arrival
    .asObservable()
    .skip(1) // ensures we don't re-emit an arrival on reboot
    .filter { $0 != nil }
    .map { $0! }
    .shareReplay(0)

  private let departure = Variable<SetTransitionState?>(nil)
  lazy private(set) var departures: Observable<(SetTransitionState)> = self.departure
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
    .shareReplay(0)

  lazy private(set) var placesObserver: AnyObserver<SketchUpdate<Place>> = AnyObserver { event in
    if case .next(let placesSketchUpdate) = event {
      if let merged = placesSketchUpdate.merged.first {
        self.handleMerge(merged)
      }
      if let added = placesSketchUpdate.added.first {
        let stateType: SetTransitionState.StateType = added.predictedParent != nil ? .known : .between
        let state = SetTransitionState(
          type: stateType,
          id: added.predictedParent,
          start: added.lastUpdate,
          end: added.lastUpdate,
          offset: TimeZone.current.secondsFromGMT()
        )
        self.add(state)
      }
    }
  }
  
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
    guard let lastKnownState = lastKnownState.value, let lastState = lastState.value else {
      if case .known = newState.type {
        log(4444)
        self.lastKnownState.value = newState.update(type: .known)
        self.lastState.value = newState
      }
      return
    }

    // grab this value in case we need it to trigger Departure
    switch (lastState.type, newState.type) {

    case (.known, .known) where lastKnownState.id == newState.id:
      // Calculate the time passed since we left the last known place and returned to there
      var betweenStateGap = calendar.dateComponents([.minute], from: lastKnownState.end, to: newState.start).minute!
      // this check would go away if checkout was getting true between points
      if betweenStateGap < maximumStateGapThreshold {
        self.lastKnownState.value = lastKnownState.extend(end: newState.end)
      } else {
        self.lastKnownState.value = newState.update(type: .known)
      }

      betweenStateGap = calendar.dateComponents([.minute], from: lastState.end, to: newState.start).minute!
      if self.lastState.value?.id == newState.id && betweenStateGap < maximumStateGapThreshold {
        self.lastState.value = self.lastState.value?.extend(end: newState.end)
      } else {
        self.lastState.value = newState
      }

      self.uncertainState.value = nil

    case (.known, .known):
      if lastState.id == newState.id {
        let betweenStateGap = calendar.dateComponents([.minute], from: lastState.end, to: newState.start).minute!
        if betweenStateGap < maximumStateGapThreshold {
          self.lastState.value = lastState.extend(end: newState.end)
          if lastState.id != self.uncertainState.value?.id {
            self.uncertainState.value = self.lastState.value!.update(type: .uncertain)
          }
        } else {
          self.lastState.value = newState
          self.uncertainState.value = newState.update(type: .uncertain)
        }
      } else {
        self.lastState.value = newState
      }

      // lastState can swing back and forth between a few states
      // uncertainState should pin to the the most relevant and keep tracking until signaled to flush (maximumStateGapThreshold)
      if let uncertain = self.uncertainState.value, let unid = uncertain.id, unid == newState.id {
        let betweenStateGap = calendar.dateComponents([.minute], from: lastState.end, to: newState.start).minute!
        if betweenStateGap < maximumStateGapThreshold {
          self.uncertainState.value = uncertain.extend(end: newState.end)
          if certaintyThreshold <= uncertainState.value!.duration {
            log(230)
            // our uncertain location just became certain
            stateChange.value = (self.lastKnownState.value!, self.uncertainState.value!)
            self.lastKnownState.value = self.uncertainState.value?.update(type: .known)
            self.uncertainState.value = nil
          }
        }
      }

    case (.between, .known) where lastKnownState.id == newState.id:
      // Calculate the time passed since we left the last known place and returned to there
      let betweenStateGap = calendar.dateComponents([.minute], from: lastKnownState.end, to: newState.start).minute!
      /*
       this probably doesn't happen in the current system, but indicates that we are getting points that
       are not at a known location.
       */
      if betweenStateGap < maximumStateGapThreshold {
        // We weren't gone for long, so just extend the dutation of our last known place
        self.lastKnownState.value = lastKnownState.extend(end: newState.end)
        self.uncertainState.value = nil
      } else {
        // We were gone for a while, so throw out our old record of the known place and start tracking it again from scratch
        self.lastKnownState.value = newState.update(type: .known)
        self.uncertainState.value = nil
      }

      self.lastState.value = newState
      
    // in this case, we are tracking an uncertain state that we see again. so let's update how long we've been there
    // if it passes the threshold, we should trigger the old transition we wern't certain about
    case (.between, .known) where self.uncertainState.value?.id == newState.id:
      if let uncertain = self.uncertainState.value {
        // Calculate the time passed since we left the last known place and returned to there
        let timeGap = calendar.dateComponents([.minute], from: uncertain.end, to: newState.start).minute!
        /*
         this probably doesn't happen in the current system, but indicates that we are getting points that
         are not at a known location.
         */
        if timeGap < maximumStateGapThreshold {
          // We weren't gone for long, so just extend the dutation of our last known place
          self.uncertainState.value = uncertain.extend(end: newState.end)
          if certaintyThreshold <= uncertain.duration {
            log(433)
            stateChange.value = (self.lastKnownState.value!, self.uncertainState.value!)
            // our uncertain location just became certain
            self.lastKnownState.value = self.uncertainState.value?.update(type: .known)
            self.uncertainState.value = nil
          }
        } else {
          // We were gone for a while, so throw out our old record of the known place and start tracking it again from scratch
          self.uncertainState.value = newState.update(type: .uncertain)
        }
        // arrive
      }
      self.lastState.value = newState

    case (.between, .known):
      self.lastState.value = newState

    case (_, .between):
      if let arrive = arrival.value, arrivalStatus.value {
        log(5)
        if let lastState = self.lastState.value, arrive.id == lastState.id {
          if arrivalThreshold <= newState.end.timeIntervalSince(lastState.end) {
            log(512)
            departure.value = lastState
            arrivalStatus.value = false
            arrival.value = nil
          }
        }
        else if let uncertain = self.uncertainState.value, arrive.id == uncertain.id {
          if arrivalThreshold <= newState.end.timeIntervalSince(uncertain.end) {
            log(523)
            departure.value = lastState
            arrivalStatus.value = false
            arrival.value = nil
          }
        }
        else if let known = self.lastKnownState.value, arrive.id == known.id {
          if arrivalThreshold <= newState.end.timeIntervalSince(known.end) {
            log(524)
            departure.value = known
            arrivalStatus.value = false
            arrival.value = nil
          }
        }
      }

    default: // case (.known, .unknown):
      log(-99, msg: "\(lastState.type) \( newState.type)")
      break
    }
    
    /*
      Just figure out what state we are in and which we just updated
    */

    switch(newState.type, self.lastKnownState.value?.end == newState.end, self.uncertainState.value?.end == newState.end, arrivalStatus.value) {

    case (.known, true, _, true):
      // we have been recording arrivals alread, and it appears we are at lastKnownState (again)
      // we never want to do this one right out of backgrounded (it will do repeat notifications)
      log(7)
      if let known = self.lastState.value, arrival.value?.id != known.id, arrivalThreshold <= known.duration {
        log(711)
        arrival.value = self.lastState.value //known but contains the latest arrival start
        arrivalStatus.value = true
      }

    case (.known, true, _, false):
      log(1)
      if let lastState = self.lastState.value, arrivalThreshold <= lastState.duration {
        log(122)
        arrival.value = lastState //known
        arrivalStatus.value = true
      }

    case (.known, false, true, _):
      // we have been recording arrivals, and our uncertain state looks like a new arrival
      log(2)
      if let uncertain = self.uncertainState.value, uncertain.id != arrival.value?.id && arrivalThreshold <= uncertain.duration {
        // register a new arrival
        log(211)
        arrival.value = self.lastState.value //uncertain
        arrivalStatus.value = true
      }

    case (.known, false, false, true):
      log(3)
      if let lastState = self.lastState.value, arrivalThreshold <= lastState.duration {
        log(31)
        if arrival.value?.id != lastState.id {
          // case where we missed some travel in between two known places...
          if let known = self.lastKnownState.value, arrival.value?.id == known.id {
            log(3111)
            /* If we wanted to trigger a missed departure after the fact, we'd do it here */
            arrival.value = lastState
            arrivalStatus.value = true
          } else if let uncertain = self.uncertainState.value, arrival.value?.id == uncertain.id {
            log(3112)
            /* If we wanted to trigger a missed departure after the fact, we'd do it here */
            arrival.value = lastState
            arrivalStatus.value = true
          } else {
            log(3113)
            // fall back to at least trigger Arrival
            arrival.value = lastState
            arrivalStatus.value = true
          }
        }
      }

    case (.known, false, false, false):
      log(4)
      if let lastState = self.lastState.value, arrivalThreshold <= lastState.duration {
        log(41)
        arrival.value = lastState //known
        arrivalStatus.value = true
      }
    default:
      log(9)
      break
    }
  }
  func log(_ code: Int, msg: String? = "") {
    /* Little helper for me because debugging this stuff is getting really hard all in my head */
    if true && code > 10 {
      let dtf = DateFormatter()
      dtf.timeZone = TimeZone.current
      dtf.dateFormat = "HH:mm:ss"
      let now = dtf.string(from: Date())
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
    log(6)
    if let _ = arrival.value, arrivalStatus.value {
      if let laststate = lastState.value, laststate.type == .known, arrivalThreshold <= laststate.duration {
        log(61)
        departure.value = laststate //depart
      } else if let uncertain = uncertainState.value, let known = lastKnownState.value, uncertain.end > known.end, arrivalThreshold <= uncertain.duration {
        log(62)
        departure.value = uncertain
      } else if let uncertain = uncertainState.value, arrivalThreshold <= uncertain.duration {
        log(63)
        departure.value = uncertain
      } else if let known = lastKnownState.value, arrivalThreshold <= known.duration {
        log(64)
        departure.value = known
      } else {
        log(65)
        departure.value = arrival.value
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

}
