/// Items that conform to Updatable provide a function that is called when the 
/// state of the SDK is updated by an external event.
protocol Updatable {
  func update()
}
