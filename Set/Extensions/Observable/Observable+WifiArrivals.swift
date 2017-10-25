//import Foundation
//import CoreLocation
//
//// This method will monitor Wifi arrivals when GPS visits are the main source of information.
//// * If a Wifi arrival is observed
//// * * when not arrived at a gps location
//// * * and the wifi has a known location
//// * Register an arrival to the gps location
//extension ObservableType where Self.E == (WifiRecord?, Bool) {
//  func convertWifiArrivals(wifiLocations: WifiLocations, placesSketch: Clusters) -> Observable<(GPSVisitEvent, Cluster)> {
//    return self
//      .map { input -> (GPSVisitEvent, Cluster)? in
//        guard input.1 == true,
//              let record = input.0, // we are connected to wifi
//              let wifi = wifiLocations.find(byBSSID: record.bssid),
//              let clusterId = wifi.clusterId, // our connected wifi has a gps location
//              let cluster = placesSketch.find(byId: clusterId) // our cluster is known
//          else {
//          return nil
//        }
//        // Create the proper visit action
//        let action: VisitAction = .arrive(time: record.recordDate)
//        // Create an Arrival event
//        let event = GPSVisitEvent(
//          action: action,
//          coordinate: CLLocationCoordinate2DMake(cluster.median[1], cluster.median[0]),
//          horizontalAccuracy: 10
//        )
//        return (event, cluster)
//      }
//      .filter { $0 != nil }
//      .map{ $0! }
//      .asObservable()
//  }
//}
