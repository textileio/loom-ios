import Foundation
import RxSwift
import Sketches

class SetCheckOutIn {
  private let calendar = Calendar.current
  // how long it takes to be certain of a new state
  private let certaintyThreshold = 60 * 12.0 // 12 minutes
  private let arrivalThreshold = 60.0 // 1 minutes
  /// Minimum minutes allowed out of a current state without checkout
  private let maximumStateGapThreshold: Int = 60 * 1 // one hour
  /// Maximum minutes allowed in a transition
  private let maximumStateChangeThreshold: Int = 60*3 // four hours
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
      
      if let merged = placesSketchUpdate.merged.first {
        self.handleMerge(merged)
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
    self.lastState.value = lastKnownState
    self.uncertainState.value = uncertainState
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
    // To start tracking check out/in we need a last known state, and implicitly a last state
    guard let lastKnownState = lastKnownState.value, let lastState = lastState.value else {
      if case .known = newState.type {
        self.lastKnownState.value = newState.update(type: .known)
        self.lastState.value = newState
      }
      return
    }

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
        self.lastState.value = newState
      }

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

    if let idd = newState.id {
      var id = idd
      id = id[id.startIndex..<id.index(id.startIndex, offsetBy: 8)]
      print(newState.type, newState.end, id)
    }
    // Just figure out what state we are in and which we just updated
    switch(newState.type, self.hasTrackedArrivals, self.lastKnownState.value?.end == newState.end, self.uncertainState.value?.end == newState.end) {

    case (.known, true, true, _):
      // we have been recording arrivals alread, and it appears we are at lastKnownState (again)
      // we never want to do this one right out of backgrounded (it will do repeat notifications)
      if let known = self.lastKnownState.value, known.id != arrival.value?.id {
        // Register a new arrival
        arrival.value = self.lastState.value //known
        self.hasTrackedArrivals = true
      }

    case (.known, _, _, true):
      // we have been recording arrivals, and our uncertain state looks like a new arrival
      // okay out of background, very very rare repeat notifications
      if let uncertain = self.uncertainState.value, uncertain.id != arrival.value?.id && arrivalThreshold < uncertain.duration {
        // register a new arrival
        arrival.value = self.lastState.value //uncertain
        self.hasTrackedArrivals = true
      }

    case (.known, false, false, false):
      // vary rare case where we reloaded at the earliest moment of being someplace, okay to trigger
      arrival.value = self.lastState.value
      self.hasTrackedArrivals = true

    case (.between, true, _, _), (.unknown, true, _, _):
      if let _ = arrival.value {
        departure.value = newState //depart
        arrival.value = nil
      }

//    case (.between, false , _, _), (.unknown, false , _, _):
//      if departure.value == nil {
//        // we don't have  a record of arrival, so figure out where we were most recently
//        if let uncertain = self.uncertainState.value {
//          if let known = self.lastKnownState.value, known.end < uncertain.end {
//            departure.value = uncertain
//          } else if let known = self.lastKnownState.value, known.end > uncertain.end {
//            departure.value = known
//          } else {
//            departure.value = uncertain
//          }
//          self.hasTrackedArrivals = true
//        } else if let known = self.lastKnownState.value {
//          departure.value = known
//          self.hasTrackedArrivals = true
//        }
//      }

    default:
      break
    }

//    // Handle arrivals and departures for subscription APIs
//    // this happens faster, without any time delay and notifying on uncertain stop overs
//    switch (newState.type, uncertainState.value?.id == arrival.value?.id) {
//    case (.known, false):
//      if let uncertain = uncertainState.value, arrivalThreshold < uncertain.duration  {
//        arrival.value = uncertain.update(type: .known)
//        departure.value = nil
//      } else if let lastKnown = self.lastKnownState.value, arrival.value?.id != lastKnown.id && uncertainState.value == nil {
//        // This case, you left a place possibly briefly (~15 minutes) but have come back, so lastKnown is being extended but we haven't fired the re-arrival
////        // skip it if we never departed
////        if let arrive = arrival.value, arrive.id == lastKnown.id {
////          break
////        }
//        arrival.value = lastKnown
//        departure.value = nil
//      }
//    case (.between, _):
//      // only carry the old arrival forward if it existed
//      if let depart = arrival.value {
//        departure.value = depart
//        arrival.value = nil
//      }
//    default:
//      break
//    }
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
  }
  
  func getCurrent() -> (uncertain: SetTransitionState?, lastKnown: SetTransitionState?) {
    return (uncertainState.value, lastKnownState.value)
  }

}
