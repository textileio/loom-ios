import Foundation
import RxSwift
import Sketches

class SetCheckOutIn {
  private let calendar = Calendar.current
  // how long it takes to be certain of a new state
  private let certaintyThreshold = 60 * 9.0 // 9 minutes
  private let arrivalThreshold = 60.0 * 2 // 2 minutes
  /// Minimum minutes allowed out of a current state without checkout
  private let maximumStateGapThreshold: Int = 60 * 1 // one hour
  /// Maximum minutes allowed in a transition
  private let maximumStateChangeThreshold: Int = 60 * 3 // three hours
  /// Track the last observed state
  var lastState: Variable<SetTransitionState?> = Variable(nil)
  /// Object that tracks the latest known state
  var lastKnownState: Variable<SetTransitionState?> = Variable(nil)
  /// Uncertain state
  var uncertainState: Variable<SetTransitionState?> = Variable(nil)
  /// Tracks if our arrivals were missed due to app closing
  var hasTrackedArrivals: Bool = false
  
  private let stateChange = Variable<(SetTransitionState, SetTransitionState)?>(nil)
  lazy private(set) var stateChanges: Observable<(SetTransitionState, SetTransitionState)> = self.stateChange
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
    .shareReplay(0)

  // The following, arrivals and departures are managed independant of transitions
  // Transitions are for internal models and can handle delays for greater centainty
  // arrivals and departures happen closer to real-time
  private let arrival = Variable<SetTransitionState?>(nil)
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
          end: added.lastUpdate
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
  init(lastKnownState: SetTransitionState? = nil, uncertainState: SetTransitionState? = nil) {
    self.lastKnownState.value = lastKnownState
    self.uncertainState.value = uncertainState
    if let uncertain = uncertainState {
      if let known = lastKnownState, known.end > uncertain.end {
        self.lastState.value = known
        self.arrival.value = known
      } else if uncertain.duration > arrivalThreshold {
        self.lastState.value = uncertain
        self.arrival.value = uncertain
      } else {
        arrival.value = nil
      }
    } else if let known = lastKnownState {
      self.lastState.value = known
      self.arrival.value = known
    } else {
      self.arrival.value = nil
    }
    self.hasTrackedArrivals = false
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
        self.lastKnownState.value = newState.update(type: .known)
        self.lastState.value = newState
      }
      return
    }
    // grab this value in case we need it to trigger Departure
    let previousState = lastState

    switch (lastState.type, newState.type) {

    case (.known, .known) where lastKnownState.id == newState.id:
      // Calculate the time passed since we left the last known place and returned to there
      let timeGap = calendar.dateComponents([.minute], from: lastKnownState.end, to: newState.start).minute!
      // this check would go away if checkout was getting true between points
      if timeGap < maximumStateGapThreshold {
        self.lastKnownState.value = lastKnownState.extend(end: newState.end)
      } else {
        self.lastKnownState.value = newState.update(type: .known)
      }
      self.uncertainState.value = nil

      if self.lastState.value?.id == newState.id {
        self.lastState.value = self.lastState.value?.extend(end: newState.end)
      } else {
        self.lastState.value = newState
      }

    case (.known, .known):
      // extend our uncertain location if that's where we are, otherwise fall back to our lastKnown
      if let uncertain = self.uncertainState.value, let unid = uncertain.id, unid == newState.id {
        self.uncertainState.value = uncertain.extend(end: newState.end)
        if let u = self.uncertainState.value, certaintyThreshold < u.duration {
          // our uncertain location just became certain
          stateChange.value = (self.lastKnownState.value!, self.uncertainState.value!)
          self.lastKnownState.value = self.uncertainState.value?.update(type: .known)
          self.uncertainState.value = nil
        }
      } else if lastState.id == newState.id {
        let timeGap = calendar.dateComponents([.minute], from: lastState.end, to: newState.start).minute!
        if timeGap < maximumStateGapThreshold {
          self.lastState.value = lastState.extend(end: newState.end)
          self.uncertainState.value = lastState.update(type: .uncertain)
        } else {
          self.uncertainState.value = newState.update(type: .uncertain)
        }
      }

      if self.lastState.value?.id == newState.id {
        self.lastState.value = self.lastState.value?.extend(end: newState.end)
      } else {
        self.lastState.value = newState
      }

    case (.between, .between) where lastState.id == newState.id:
      // this _could_ indicate that we are at a still insignificant place
      self.lastState.value = lastState.extend(end: newState.end)

    case (.between, .between):
      // we are probably moving between non-sig clusters
      self.lastState.value = newState
      
    case (.between, .known) where lastKnownState.id == newState.id:
      // Calculate the time passed since we left the last known place and returned to there
      let timeGap = calendar.dateComponents([.minute], from: lastKnownState.end, to: newState.start).minute!
      /*
       this probably doesn't happen in the current system, but indicates that we are getting points that
       are not at a known location.
       */
      if timeGap < maximumStateGapThreshold {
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
          if certaintyThreshold < uncertain.duration {
            stateChange.value = (self.lastKnownState.value!, self.uncertainState.value!)
            // our uncertain location just became certain
            self.lastKnownState.value = self.uncertainState.value?.update(type: .known)
            self.uncertainState.value = nil
          }
        } else {
          // We were gone for a while, so throw out our old record of the known place and start tracking it again from scratch
          self.uncertainState.value = newState.update(type: .uncertain)
        }
      }
      self.lastState.value = newState

    case (.between, .known) where lastState.id == newState.id:
      // this case happens if we are at a new place that just became signficant enough to be .known
      let updateState = lastState.extend(end: newState.end)
      self.uncertainState.value = updateState.update(type: .uncertain)
      self.lastState.value = updateState

    case (.between, .known):
      // this case can only happen in the (.known, .known)
      self.uncertainState.value = newState.update(type: .uncertain)
      self.lastState.value = newState

    default: // case (.known, .unknown):
      break
    }

    // Just figure out what state we are in and which we just updated
    switch(newState.type, self.lastKnownState.value?.end == newState.end, self.uncertainState.value?.end == newState.end) {

    case (.known, true, _):
      // we have been recording arrivals alread, and it appears we are at lastKnownState (again)
      // we never want to do this one right out of backgrounded (it will do repeat notifications)
      if let known = self.lastKnownState.value, known.id != arrival.value?.id, arrivalThreshold < lastState.duration {
        // Register a new arrival
        arrival.value = self.lastState.value //known
      }

    case (.known, _, true):
      // we have been recording arrivals, and our uncertain state looks like a new arrival
      // okay out of background, very very rare repeat notifications
      if let uncertain = self.uncertainState.value, uncertain.id != arrival.value?.id && arrivalThreshold < uncertain.duration {
        // register a new arrival
        arrival.value = self.lastState.value //uncertain
        self.hasTrackedArrivals = true
      }

//    case (.known, false, false, false):
//      // vary rare case where we reloaded at the earliest moment of being someplace, okay to trigger
//      arrival.value = self.lastState.value
//      self.hasTrackedArrivals = true

    case (.known, false, false):
      if let arrive = arrival.value, let laststate = self.lastState.value, arrive.id != laststate.id {
        // case where we missed some travel in between two known places...
        if let uncertain = uncertainState.value, uncertain.end > lastKnownState.end {
          if laststate.end.timeIntervalSince(uncertain.end) > arrivalThreshold {
            departure.value = uncertain
            arrival.value = nil
          }
        } else if laststate.end.timeIntervalSince(lastKnownState.end) > arrivalThreshold {
          departure.value = lastKnownState
          arrival.value = nil
        }
      }

    case (.between, _, _),
         (.unknown, _, _):
      if let _ = arrival.value {
        // Need to figure out the last known place that you just left
        var departureState: SetTransitionState?
        if previousState.type == .known {
          departureState = previousState //depart
        } else if let uncertain = uncertainState.value, uncertain.end > lastKnownState.end {
          departureState = uncertain
        } else {
          departureState = lastKnownState
        }
        // ensure that an arrival was even triggered
        if let depart = departureState, depart.duration > arrivalThreshold {
          departure.value = depart
          arrival.value = nil
        }
      }

//    case (.between, false, _, _),
//         (.unknown, false, _, _):
//      // be pretty cautious about triggering a departure
//      // but if clearly just left, grab it
//      if previousState.type == .known {
//        departure.value = previousState
//      }
//
//      // simply let it know to grab the next arrival
//      hasTrackedArrivals = true

    default:
      break
    }
    hasTrackedArrivals = true
  }

  func triggerDeparture() {
    if let _ = arrival.value, hasTrackedArrivals {
      if let laststate = lastState.value, laststate.type == .known, laststate.duration > arrivalThreshold {
        departure.value = laststate //depart
      } else if let uncertain = uncertainState.value, let known = lastKnownState.value, uncertain.end > known.end, uncertain.duration > arrivalThreshold {
        departure.value = uncertain
      } else if let uncertain = uncertainState.value, uncertain.duration > arrivalThreshold {
        departure.value = uncertain
      } else if let known = lastKnownState.value {
        departure.value = known
      } else {
        departure.value = arrival.value
      }
      lastState.value = nil
      arrival.value = nil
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
