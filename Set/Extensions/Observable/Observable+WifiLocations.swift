import Foundation
import RxSwift

extension ObservableType where Self.E == (WifiRecord, String?) {
  func updateSketch(wifiLocations wifiLocationsSketch: WifiLocations) -> Observable<SketchUpdate<WifiLocation>> {
    return self
      .flatMap { (wifiRecord, association) -> Observable<SketchUpdate<WifiLocation>> in
        return Observable.from( wifiLocationsSketch.add(wifiRecord, association: association) )
    }
  }
}
