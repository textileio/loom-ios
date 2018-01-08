import Foundation
import CoreLocation

class LocationMedic: NSObject, CLLocationManagerDelegate {

  private let locationManager = CLLocationManager()
  private lazy var timer: Timer = Timer(timeInterval: self.timeout, repeats: false) { _ in
    print(Globals.dateFormatterWithSeconds.string(from: Date()), "completing because of timeout", to: &TextLog.log)
    self.completeWithLocation(self.inputLocation, improved: false)
  }
  private let inputLocation: CLLocation
  private let desiredAccuracy: CLLocationAccuracy
  private let timeout: TimeInterval
  private let completion: (CLLocation, Bool) -> Void
  private var canceled = false

  init(location: CLLocation, desiredAccuracy: CLLocationAccuracy, timeout: TimeInterval, completion: @escaping (CLLocation, Bool) -> Void) {
    self.inputLocation = location
    self.desiredAccuracy = desiredAccuracy
    self.timeout = timeout
    self.completion = completion
    super.init()
    locationManager.delegate = self
    locationManager.desiredAccuracy = desiredAccuracy
    locationManager.distanceFilter = kCLDistanceFilterNone
    locationManager.requestLocation()
    RunLoop.current.add(self.timer, forMode: .defaultRunLoopMode)
  }

  func cancel() {
    canceled = true
    timer.invalidate()
    locationManager.stopUpdatingLocation()
  }

  private func completeWithLocation(_ location: CLLocation, improved: Bool) {
    guard !canceled else {
      return
    }
    timer.invalidate()
    locationManager.stopUpdatingLocation()
    completion(location, improved)
  }

  func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
    guard let location = locations.last,
      location.horizontalAccuracy <= desiredAccuracy,
      location.timestamp >= inputLocation.timestamp else {
      print(Globals.dateFormatterWithSeconds.string(from: Date()), "completing because location wasn't suitable", to: &TextLog.log)
      completeWithLocation(inputLocation, improved: false)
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
