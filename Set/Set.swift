import Foundation

class Set {
  
  public static let sharedInstance: Set = Set()
  
  public static func launch(appToken: String) {
    Set.sharedInstance.launch(appToken: appToken)
  }
  
  private init() {
    
  }
  
  private func launch(appToken: String) {
    print("Launching Set.")
  }
}
