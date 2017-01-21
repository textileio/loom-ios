import Foundation
import RxSwift
import Sketches

public class SetSDK {
  
  let locationService = SetLocationService()
  
  private let disposeBag = DisposeBag()
  
  fileprivate init() {
    
  }
  
  fileprivate func launch(appToken: String, userId: String) {
    
    SetAPIClient.instance.login(withAppToken: appToken)
      .subscribe { event in
        print(event)
      }
    
//    locationService.start()
//    
//    let places = Places()
//    
//    locationService.locationData
//      .filterForPlaceness()
//      .flatMap { location in
//        return places.add(PlacesInput(x: location.coordinate.longitude, y: location.coordinate.latitude, date: location.timestamp))
//      }
//      .subscribe(onNext: { (data) in
//        print("Got some data: \(data)")
//      })
//      .addDisposableTo(disposeBag)
    
    
    
  }
}

// MARK: Static

public extension SetSDK {
  
  fileprivate static let instance: SetSDK = SetSDK()
  
  public static func launch(appToken: String, userId: String, completion: (Error?) -> ()) {
    self.instance.launch(appToken: appToken, userId: userId)
  }
}
