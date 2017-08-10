import Foundation
import RxSwift

extension ObservableType where Self.E == (WifiRecord, String?) {
  func updateSketch(wifiLocations wifiLocationsSketch: WifiLocations) -> Observable<SketchUpdate<WifiLocation>> {
    return self
      .flatMap { (wifiRecord, association) -> Observable<SketchUpdate<WifiLocation>> in
//        guard let previousDwell = tripSummary.previousDwell else { return Observable.empty() }
//        let input = TransitionsInput(
//          leftId: tripSummary.beginPlace.id,
//          rightId: tripSummary.endPlace.id,
//          value: previousDwell.duration,
//          between: tripSummary.tripDuration,
//          created: tripSummary.endTimestamp
//        )
        return Observable.from( wifiLocationsSketch.add(wifiRecord, association: association) )
    }
  }
}
