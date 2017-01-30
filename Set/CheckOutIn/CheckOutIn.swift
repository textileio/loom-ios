import Foundation
import RxSwift
import Sketches

class SetCheckOutIn {
  
  private let calendar = Calendar.current
  /// Minimum minutes allowed out of a current state without checkout
  private let minuteStateChangeThreshold: Int = 30
  /// Maximum minutes allowed in a transition
  private let maximumStateChangeThreshold: Int = 60*12
  /// Track the last observed state
  var lastState: SetState?
  /// Object that tracks the latest known state
  var lastKnownState: SetState?
  private let stateChange = Variable<(SetState, SetState)?>(nil)
  lazy private(set) var stateChanges: Observable<(SetState, SetState)> = self.stateChange
    .asObservable()
    .filter { $0 != nil }
    .map { $0!}
  
  lazy private(set) var placesObserver: AnyObserver<SketchUpdate<Place>> = AnyObserver { event in
    if case .next(let placesSketchUpdate) = event {
      guard let added = placesSketchUpdate.added.first else { return }
      
      // Nicely handle updating internal States if internal states were just merged away
      if let merged = placesSketchUpdate.merged.first {
        if let lastKnownState = self.lastKnownState, let id = lastKnownState.id {
          if lastKnownState.id == merged.1.id {
            self.lastKnownState?.id = merged.0.id
          }
        }
        if let lastState = self.lastState, let id = lastState.id {
          if lastState.id == merged.1.id {
            self.lastState?.id = merged.0.id
          }
        }
      }
      
      let state = SetState()
      state.id = added.predictedParent
      state.start = added.lastUpdate
      state.end = added.lastUpdate
      if let _ = added.predictedParent {
        state.type = .known
      } else {
        state.type = .between
      }
      self.add(state)
    }
  }
  
  /**
   Initializes a new CheckOutIn manager.
   
   - Parameters:
   - state: the currently stored SetState in realm, or none
   
   */
  init(state: SetState? = nil) {
    self.lastKnownState = state
  }
  
  /**
   Sends the record of a State (currently places)
   
   - Parameters:
   - state: the currently known SetState
   
   */
  func add(_ newState: SetState) {
    // To start tracking check out/in we need a last known state, and implicitly a last state
    guard let lastKnownState = lastKnownState, let lastState = lastState else {
      if case .known = newState.type {
        self.lastKnownState = newState
        self.lastState = newState
      }
      return
    }
    
    switch (lastState.type, newState.type) {
    
    case (.known, .known) where lastState.id == newState.id:
      //print("Same place")
      self.lastKnownState?.end = newState.end
      self.lastState = newState
    
    case (.known, .between), (.between, .between):
      //print("Moving from known to between")
      self.lastState = newState
      
    case (.between, .known) where lastKnownState.id == newState.id:
      //print("Moving from between back to our last known place")
      // Calculate the time passed since we left the last known place and returned to there
      let timeGap = calendar.dateComponents([.minute], from: lastKnownState.end, to: newState.start).minute!
      if timeGap < minuteStateChangeThreshold {
        // We weren't gone for long, so just extend the dutation of our last known place
        self.lastKnownState?.end = newState.end
        self.lastState = newState
      } else {
        // We were gone for a while, so throw out our old record of the known place and start tracking it again from scratch
        self.lastKnownState = newState
        self.lastState = newState
      }
      
    case (.between, .known) where lastKnownState.id != newState.id, (.known, .known) where lastKnownState.id != newState.id:
      //print("Moving from between to a different known place")
      let timeGap = calendar.dateComponents([.minute], from: lastKnownState.end, to: newState.start).minute!
      if timeGap < maximumStateChangeThreshold {
        // **** Issue checkout/checkin ****
        stateChange.value = (self.lastKnownState!, newState)
        self.lastKnownState = newState
        self.lastState = newState
      } else {
        // Ignore the transition, just start tracking the new known place
        self.lastKnownState = newState
        self.lastState = newState
      }
    
    default: // case (.known, .unknown):
      //print("Unknown new state, reset")
      self.lastKnownState = nil
      self.lastState = nil
    }
  }
}
