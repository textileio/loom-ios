import Foundation
import RxSwift

class SetCheckOutIn {
  
  /// Minimum minutes allowed out of a current state without checkout
  private let minuteStateChangeThreshold: Int = 30
  /// Maximum minutes allowed in a transition
  private let maximumStateChangeThreshold: Int = 60*12
  /// Object stored in realm that tracks the latest known state
  var currentState: SetState
  
  /**
   Initializes a new CheckOutIn manager.
   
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
  func add(_ state: SetState) -> Observable<(SetState, SetState)>  {
    let calendar = Calendar.current
    switch currentState.type {
    case .known:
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
    case .between:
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
          currentState.type = .known
        }
        // todo, sync currentState to realm
      }
    default:
      currentState = state
      currentState.type = .known
      // todo, sync currentState to realm
    }
    return Observable.empty()
  }
}
