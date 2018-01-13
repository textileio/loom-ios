import Foundation
import CoreLocation

class LocationMedic: NSObject, CLLocationManagerDelegate {

  private let locationManager = CLLocationManager()
  private var timer: Timer!
  private let inputLocation: CLLocation
  private let desiredAccuracy: CLLocationAccuracy
  private let completion: (CLLocation, Bool) -> Void
  private var canceled = false

  init(location: CLLocation, desiredAccuracy: CLLocationAccuracy, timeout: TimeInterval, completion: @escaping (CLLocation, Bool) -> Void) {
    self.inputLocation = location
    self.desiredAccuracy = desiredAccuracy
    self.completion = completion
    super.init()
    timer = .scheduledTimer(withTimeInterval: timeout, repeats: false) { _ in
      print(Globals.dateFormatterWithSeconds.string(from: Date()), "completing because of timeout", to: &TextLog.log)
      self.completeWithLocation(self.inputLocation, improved: false)
    }
    locationManager.delegate = self
    locationManager.desiredAccuracy = desiredAccuracy
    locationManager.distanceFilter = kCLDistanceFilterNone
    locationManager.allowsBackgroundLocationUpdates = true
    locationManager.startUpdatingLocation()
  }

  func cancel() {
    canceled = true
    timer.invalidate()
    locationManager.stopUpdatingLocation()
  }

  private func completeWithLocation(_ location: CLLocation, improved: Bool) {
    timer.invalidate()
    locationManager.stopUpdatingLocation()
    if !canceled {
      completion(location, improved)
    }
  }

  func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
    guard let location = locations.last,
      location.horizontalAccuracy <= desiredAccuracy,
      location.timestamp >= inputLocation.timestamp
    else {
      return
    }
    print(Globals.dateFormatterWithSeconds.string(from: Date()), "completing with improved location", to: &TextLog.log)
    completeWithLocation(location, improved: true)
  }

  func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
    print(Globals.dateFormatterWithSeconds.string(from: Date()), "completing because of error:", error.localizedDescription, to: &TextLog.log)
    completeWithLocation(inputLocation, improved: false)
  }
}
