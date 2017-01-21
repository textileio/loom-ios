import Foundation
import RxSwift

public class SetSDK {
  
  let locationService = SetLocationService()
  
  private let disposeBag = DisposeBag()
  
  fileprivate init() {
    
  }
  
  fileprivate func launch(userId: String) {
    print("Launching Set.")
    
    locationService.start()
    
    locationService.locationData
      .subscribe(onNext: { (data) in
        print("Got some data: \(data)")
      })
      .addDisposableTo(disposeBag)
    
  }
}

// MARK: Static

public extension SetSDK {
  
  fileprivate static let instance: SetSDK = SetSDK()
  
  public static func launch(appToken: String, userId: String, completion: (Error?) -> ()) {
    self.instance.launch(userId: userId)
  }
}
