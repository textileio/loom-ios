internal extension SetSDK {

  internal func getStateInstance() -> (current: SetTransitionState?, last: SetTransitionState?) {
    let currentStates = checkOutIn.getCurrent()
    let lastKnownState = currentStates.uncertain ?? currentStates.lastKnown
    let lastState = checkOutIn.lastState.value
    return (current: lastKnownState, last: lastState)
  }

  internal func getStateInstanceFull() -> (uncertain: SetTransitionState?, known: SetTransitionState?, last: SetTransitionState?) {
    let lastKnownState = checkOutIn.lastKnownState.value
    let uncertainState = checkOutIn.uncertainState.value
    let lastState = checkOutIn.lastState.value
    return (uncertain: uncertainState, known: lastKnownState, last: lastState)
  }

  internal func getNextFromUnknown() -> MarkovPrediction? {
    guard let lastKnownState = checkOutIn.lastKnownState.value,
      let lastKnownStateId = lastKnownState.id,
      let lastKnownPlace = placesSketch.find(byId: lastKnownStateId) else {
        return nil
    }
    return nextFromUnknown(leftId: lastKnownPlace.id, time: lastKnownState.end)
  }

  internal func printTransitionLogs() {
    transitionLogsSketch.printAll()
  }
}
