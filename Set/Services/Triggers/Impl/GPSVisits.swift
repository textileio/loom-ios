import CoreLocation
import UIKit

internal final class GPSVisits: NSObject, Trigger {

  let trigger: (TickType, @escaping () -> Void) -> Void

  private let locationManager = CLLocationManager()
  private var processingArrivalData: (CLVisit, LocationMedic, UIBackgroundTaskIdentifier)?

  init(trigger: @escaping (TickType, @escaping () -> Void) -> Void) {
    self.trigger = trigger
    super.init()
    locationManager.delegate = self
    locationManager.pausesLocationUpdatesAutomatically = false
    handleAuthorizationStatus()
  }

  fileprivate func handleAuthorizationStatus(_ status: CLAuthorizationStatus? = nil) {
    let status = status ?? CLLocationManager.authorizationStatus()
    switch status {
    case .authorizedAlways:
      locationManager.allowsBackgroundLocationUpdates = true
      locationManager.startMonitoringVisits()
    default:
      locationManager.stopMonitoringVisits()
    }
  }
}

extension GPSVisits: CLLocationManagerDelegate {

  func locationManager(_ manager: CLLocationManager, didVisit visit: CLVisit) {
    if visit.departureDate != .distantFuture {
      // Create a closure that can be called to process the departure
      let processDeparture: (@escaping () -> Void) -> Void = { completion in
        print(Globals.dateFormatterWithSeconds.string(from: Date()), "departure with accuracy:", visit.horizontalAccuracy, to: &TextLog.log)
        let arrivalTime: Date? = visit.arrivalDate != .distantPast ? visit.arrivalDate : nil
        let action = VisitAction.depart(arrivalTime: arrivalTime, departureTime: visit.departureDate)
        self.trigger(
          .gpsVisit(
            event: GPSVisitEvent(
              action: action,
              coordinate: visit.coordinate,
              horizontalAccuracy: visit.horizontalAccuracy
            )
          ),
          completion
        )
      }
      // If we're currently processing an arrival, cancel the processing and just
      // trigger the original arrival data and then trigger the departure we just received
      if let arrivalData = processingArrivalData {
        print(Globals.dateFormatterWithSeconds.string(from: Date()), "canceling processing arrival", to: &TextLog.log)
        arrivalData.1.cancel()
        let action = VisitAction.arrive(time: arrivalData.0.arrivalDate)
        let endBgTask: () -> Void = {
          UIApplication.shared.endBackgroundTask(arrivalData.2)
        }
        trigger(
          .gpsVisit(
            event: GPSVisitEvent(
              action: action,
              coordinate: arrivalData.0.coordinate,
              horizontalAccuracy: arrivalData.0.horizontalAccuracy
            )
          ),
          { processDeparture(endBgTask) }
        )
        processingArrivalData = nil
      } else {
        processDeparture({})
      }
    } else if visit.arrivalDate != .distantPast {
      print(Globals.dateFormatterWithSeconds.string(from: Date()), "processing arrival with accuracy:", visit.horizontalAccuracy, to: &TextLog.log)
      let location = CLLocation(
        coordinate: visit.coordinate,
        altitude: 0,
        horizontalAccuracy: visit.horizontalAccuracy,
        verticalAccuracy: 0,
        timestamp: visit.arrivalDate
      )
      let bgTaskId = UIApplication.shared.beginBackgroundTask {
      }
      let medic = LocationMedic(
        location: location,
        desiredAccuracy: 30,
        timeout: 20) { location, improved in
          print(Globals.dateFormatterWithSeconds.string(from: Date()), "got medic arrival with accuracy:", location.horizontalAccuracy, "improved:", improved, to: &TextLog.log)
          let action = VisitAction.arrive(time: visit.arrivalDate) // The real arrival time
          self.trigger(
            .gpsVisit(
              event: GPSVisitEvent(
                action: action,
                coordinate: location.coordinate, // The improved coordinate
                horizontalAccuracy: location.horizontalAccuracy
              )
            )
          ) {
            UIApplication.shared.endBackgroundTask(bgTaskId)
          }
          self.processingArrivalData = nil
        }
      processingArrivalData = (visit, medic, bgTaskId)
    }
  }

  func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
    handleAuthorizationStatus(status)
  }
}
