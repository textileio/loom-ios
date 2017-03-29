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
          if self.MinNonStationaryDistance < current.location.horizontalAccuracy {
            return false
          }
          if self.MinNonStationaryDistance < previous.location.horizontalAccuracy {
            return true
          }
          if current.location.timestamp.timeIntervalSince(previous.location.timestamp) > 60.0 * 4 {
            // previous is too old to believe anymore, accept current
            return true
          }
          if current.location.distance(from: previous.location) < self.MinNonStationaryDistance / 2 {
            // current is close enough to old to believe, accept
            return true
          }
        }
        // all else, ignore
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
          return false
        case .walking, .running:
          return newData.location.distance(from: lastStationaryLocation) < self.MinNonStationaryDistance
        case .stationary:
          return true
        }
      }
      .map { $0.0.location }
  }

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
          if self.MinNonStationaryDistance < current.location.horizontalAccuracy {
            return false
          }
          if self.MinNonStationaryDistance < previous.location.horizontalAccuracy {
            return true
          }
          if current.location.timestamp.timeIntervalSince(previous.location.timestamp) > 60.0 * 4 {
            // previous is too old to believe anymore, accept current
            return true
          }
          if current.location.distance(from: previous.location) < self.MinNonStationaryDistance / 2 {
            // current is close enough to old to believe, accept
            return true
          }
        }
        // all else, ignore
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
        case .walking, .running:
          return newData.location.distance(from: lastStationaryLocation) >= self.MinNonStationaryDistance
        case .stationary:
          return false
        }
      }
      .map { $0.0.location }
  }
}
