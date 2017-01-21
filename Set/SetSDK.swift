import Foundation
import RxSwift

public class SetSDK {
  
  public static let sharedInstance: SetSDK = SetSDK()
  
  public static func launch(appToken: String) {
    SetSDK.sharedInstance.launch(appToken: appToken)
  }
  
  let locationService = SetLocationService()
  
  private let disposeBag = DisposeBag()
  
  private init() {
    
  }
  
  private func launch(appToken: String) {
    print("Launching Set.")
    
    locationService.start()
    
    locationService.locationData
      .subscribe(onNext: { (data) in
        print("Got some data: \(data)")
      })
      .addDisposableTo(disposeBag)
    
  }
}
