import Foundation
import RxSwift

class SetCheckInOut {
  
  /// Minimum minutes allowed out of a current state without checkout
  private let minuteStateChangeThreshold: Int = 30
  /// Maximum minutes allowed in a transition
  private let maximumStateChangeThreshold: Int = 60*12
  /// Object stored in realm that tracks the latest known state
  public var currentState: SetState
  
  /**
   Initializes a new CheckInOut manager.
   
   - Parameters:
   - state: the currently stored SetState in realm, or none
   
   */
  init(state: SetState = SetState()) {
    self.currentState = state
  }
  
  /**
   Sends the record of a State (currently places)
   
   - Parameters:
   - state: the currently known SetState
   
   */
  public func add(_ state: SetState) -> Observable<(SetState, SetState)>  {
    let calendar = Calendar.current
    switch currentState.type {
    case 1:
      // check if state changed
      if currentState.id != state.id {
        let components = calendar.dateComponents([.minute], from: currentState.end, to: state.start)
        if components.minute! < maximumStateChangeThreshold {
          // issue checkout/checkin
          let result = Observable.just((currentState, state))
          currentState = state
          return result
        } else {
          currentState = state
        }
      } else {
        // just update clock. todo, sync currentState to realm
        currentState.end = state.end
      }
    case 2:
      // check if state changed
      if currentState.id != state.id {
        let components = calendar.dateComponents([.minute], from: currentState.end, to: state.start)
        if components.minute! < maximumStateChangeThreshold {
          // issue checkout/checkin
          let result = Observable.just((currentState, state))
          currentState = state
          return result
        } else {
          currentState = state
        }
      } else {
        let components = calendar.dateComponents([.minute], from: currentState.end, to: state.start)
        if components.minute! < minuteStateChangeThreshold {
          currentState.end = state.end
        } else {
          currentState = state
          currentState.type = 1
        }
        // todo, sync currentState to realm
      }
    default:
      currentState = state
      currentState.type = 1
      // todo, sync currentState to realm
    }
    return Observable.empty()
  }
}
