import Foundation

public class SetSDK {
  
  public static let sharedInstance: SetSDK = SetSDK()
  
  public static func launch(appToken: String) {
    SetSDK.sharedInstance.launch(appToken: appToken)
  }
  
  private init() {
    
  }
  
  private func launch(appToken: String) {
    print("Launching Set.")
  }
}
