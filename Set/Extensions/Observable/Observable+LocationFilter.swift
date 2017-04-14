import Foundation
import RxSwift
import CoreLocation

extension ObservableType where Self.E == SetPoint {

  private var MinNonStationaryDistance: Double { return 50.0 }

  func filterForPlaceness() -> Observable<CLLocation> {
    // Experiment with Moving Window of locations to ensure no sudden stationary point jumps
    let lastStationaryLocation = self
      .scan(Array<SetPoint>()) { seed, newValue in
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
          if self.MinNonStationaryDistance / 2 < current.location.horizontalAccuracy {
            return false
          }
          if self.MinNonStationaryDistance / 2 < previous.location.horizontalAccuracy {
            return false
          }
          if current.location.distance(from: previous.location) > self.MinNonStationaryDistance  {
            // current is close enough to old to believe, accept
            return false
          }
          
          return true // not sure i love the default true.
        }
      }
      .map { $0.last!.location }

//    let lastStationaryLocation = self
//      .filter { $0.activityType == .stationary && $0.location.horizontalAccuracy < self.MinNonStationaryDistance }
//      .map { $0.location }

    return Observable.combineLatest(self, lastStationaryLocation) { $0 }
      .filter { newData, lastStationaryLocation in
        switch newData.activityType {
        case .cycling, .automotive:
          return false
        case .walking, .running:
          return newData.location.distance(from: lastStationaryLocation) < self.MinNonStationaryDistance
        case .stationary:
          return true
        }
      }
      .map { $0.0.location }
  }

  /* The objective of this filter is to conservatively send points 
     whenever it is certain that the point could be a good example of 
     a user moving out of a known place, but the point isn't a random wander etc.
     It is used to trigger onDeparture even when a point isn't processed through
     Places sketch
  */
  func triggerForNonPlaceness() -> Observable<CLLocation> {
    // Experiment with Moving Window of locations to ensure no sudden stationary point jumps
    let lastStationaryLocation = self
      .scan(Array<SetPoint>()) { seed, newValue in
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
          if self.MinNonStationaryDistance / 2 < current.location.horizontalAccuracy {
            return false
          }
          if self.MinNonStationaryDistance / 2 < previous.location.horizontalAccuracy {
            return false
          }
          if current.location.timestamp.timeIntervalSince(previous.location.timestamp) > 60.0 * 4 {
            // previous is too old to believe anymore, accept current
            return true
          }
          if current.location.distance(from: previous.location) < self.MinNonStationaryDistance / 4 {
            // current is close enough to old to believe, accept
            return true
          }
        }
        return false
      }
      .map { $0.last!.location }

//    let lastStationaryLocation = self
//      .filter { $0.activityType == .stationary && $0.location.horizontalAccuracy < self.MinNonStationaryDistance }
//      .map { $0.location }

    return Observable.combineLatest(self, lastStationaryLocation) { $0 }
      .filter { newData, lastStationaryLocation in
        switch newData.activityType {
        case .cycling, .automotive:
          return true
        case .running:
          return newData.location.distance(from: lastStationaryLocation) >= 2 * self.MinNonStationaryDistance
        case .walking:
          return newData.location.distance(from: lastStationaryLocation) >= self.MinNonStationaryDistance
        case .stationary:
          return false
        }
      }
      .map { $0.0.location }
  }
}
