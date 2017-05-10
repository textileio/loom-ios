import Foundation
import RxSwift
import CoreLocation

extension ObservableType where Self.E == SetPoint {

  private var MinNonStationaryDistance: Double { return 50.0 }

  func filterForPlaceness() -> Observable<SetPoint> {

    return self.filter { $0.suitability == .place }
  }

  /* The objective of this filter is to conservatively send points 
     whenever it is certain that the point could be a good example of 
     a user moving out of a known place, but the point isn't a random wander etc.
     It is used to trigger onDeparture even when a point isn't processed through
     Places sketch
  */
  func triggerForNonPlaceness() -> Observable<CLLocation> {
    // Experiment with Moving Window of locations to ensure no sudden stationary point jumps
    let lastConsideredLocation = self
      .scan([SetPoint]()) { seed, newValue in
        // grab the current and the most recent previous to analyze together
        if let lastSeed = seed.last {
          return [lastSeed, newValue]
        } else {
          return [newValue, newValue]
        }
      }
      .filter { setPoints -> Bool in
        guard let current = setPoints.last, let previous = setPoints.first else {
          return false
        }
        switch (current.activityType == .stationary, previous.activityType == .stationary) {
        case(false, _): // current isn't stationary, ignore
          return false
        case(true, false): // previous isn't stationary, accept current
          return true
        case(true, true): // both are stationary, ensure good quality in current
          if self.MinNonStationaryDistance / 2 < current.filteredLocation.horizontalAccuracy {
            return false
          }
          if self.MinNonStationaryDistance / 2 < previous.filteredLocation.horizontalAccuracy {
            return false
          }
          if current.filteredLocation.timestamp.timeIntervalSince(previous.filteredLocation.timestamp) > 60.0 * 4 {
            // previous is too old to believe anymore, accept current
            return true
          }
          if current.filteredLocation.distance(from: previous.filteredLocation) < self.MinNonStationaryDistance / 2 {
            // current is close enough to old to believe, accept
            return true
          }
        }
        return false
      }
      .map { $0.last!.filteredLocation }

    return Observable.combineLatest(self, lastConsideredLocation) { $0 }
      .filter { newData, lastConsideredLocation in
        switch newData.activityType {
        case .cycling, .automotive:
          return true
        case .running:
          return newData.filteredLocation.distance(from: lastConsideredLocation) >= 2 * self.MinNonStationaryDistance
        case .walking:
          return newData.filteredLocation.distance(from: lastConsideredLocation) >= 2 * self.MinNonStationaryDistance
        case .stationary:
          return false
        }
      }
      .map { $0.0.filteredLocation }
  }
}
