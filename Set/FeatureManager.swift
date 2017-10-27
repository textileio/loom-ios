import Foundation
import CoreLocation

internal final class FeatureManager: Updatable {

  private let instance: SetSDK
  let state: FeatureState

  init(instance: SetSDK = SetSDK.instance) {
    self.instance = instance
    self.state = FeatureState(instance: instance)
  }

  func update() {
    state.update(getInput())
  }

  func getInput() -> FeatureProducerInput {
    var place: CurrentPlace?
    var trip: CurrentTrip?

    // First, check location-enabled place and trip
    if instance.locationEnabled.value {
      switch instance.locationState.currentState.value {

      case .place(let cluster, let begin, _):
        let label = instance.labelsSketch.find(byAssociation: cluster.id).first.flatMap {
          $0.text
        }
        place = CurrentPlace(id: cluster.id,
                             start: begin,
                             duration: instance.locationState.currentState.value.duration,
                             location: CLLocationCoordinate2D(latitude: cluster.median[1],
                                                              longitude: cluster.median[0]),
                             label: label)

      case .trip(let begin, let from, _):
        let mode = TripMode(rawValue: instance.locationState.tripMonitor.pimaryMode.description)
        let label = instance.labelsSketch.find(byAssociation: from.id).first.flatMap {
          $0.text
        }
        trip = CurrentTrip(startId: from.id,
                           start: begin,
                           duration: instance.locationState.currentState.value.duration,
                           distance: instance.locationState.tripMonitor.distance,
                           mode: mode,
                           startLocation: CLLocationCoordinate2D(latitude: from.median[1],
                                                                 longitude: from.median[0]),
                           startLabel: label)

      case .unknown:
        break
      }

      // Fallback to wifi-based place and trip
    } else {
      switch instance.wifiLocationState.currentState.value {

      case .place(let location, let begin, _):
        var coordinate: CLLocationCoordinate2D?
        if let clusterId = location.clusterId,
           let cluster = instance.placesSketch.find(byId: clusterId) {
          coordinate = CLLocationCoordinate2D(latitude: cluster.median[1], longitude: cluster.median[0])
        }
        let label = instance.labelsSketch.find(byAssociation: location.id).first.flatMap {
          $0.text
        }
        place = CurrentPlace(id: location.id,
                             start: begin,
                             duration: instance.wifiLocationState.currentState.value.duration,
                             location: coordinate,
                             label: label)

      case .trip(let begin, let from, _):
        var coordinate: CLLocationCoordinate2D?
        if let clusterId = from.clusterId,
           let cluster = instance.placesSketch.find(byId: clusterId) {
          coordinate = CLLocationCoordinate2D(latitude: cluster.median[1], longitude: cluster.median[0])
        }
        let label = instance.labelsSketch.find(byAssociation: from.id).first.flatMap {
          $0.text
        }
        trip = CurrentTrip(startId: from.id,
                           start: begin,
                           duration: instance.wifiLocationState.currentState.value.duration,
                           startLocation: coordinate,
                           startLabel: label)

      case .unknown:
        break
      }
    }

    // Get state start
    let stateStart: Date = place?.start ?? trip?.start ?? now

    // Get latest home cycle
    var homeCycle: CurrentCycle?
    if let nextStatesFromHome = instance.homeCyclesSketch.getAllNext() {
      var nextPlaces: [Place] = []
      for placeId in nextStatesFromHome.states {
        guard let cluster = instance.placesSketch.find(byId: placeId) else {
          continue
        }
        let coordinate = CLLocationCoordinate2D(latitude: cluster.median[1], longitude: cluster.median[0])
        let label = instance.labelsSketch.find(byAssociation: cluster.id).first.flatMap {
          $0.text
        }
        nextPlaces.append(
          Place(id: cluster.id, location: coordinate, label: label)
        )
      }
      if nextPlaces.count == nextStatesFromHome.states.count {
        homeCycle = CurrentCycle(places: nextPlaces,
                                 offsets: nextStatesFromHome.offsets,
                                 likelihood: nextStatesFromHome.likelihood,
                                 start: stateStart,
                                 timeDelta: nextStatesFromHome.current.updated.timeIntervalSince(stateStart))
      }
    }

    // Get latest work cycle
    var workCycle: CurrentCycle?
    if let nextStatesFromWork = instance.workCyclesSketch.getAllNext() {
      var nextPlaces: [Place] = []
      for placeId in nextStatesFromWork.states {
        guard let cluster = instance.placesSketch.find(byId: placeId) else {
          continue
        }
        let coordinate = CLLocationCoordinate2D(latitude: cluster.median[1], longitude: cluster.median[0])
        let label = instance.labelsSketch.find(byAssociation: cluster.id).first.flatMap {
          $0.text
        }
        nextPlaces.append(
          Place(id: cluster.id, location: coordinate, label: label)
        )
      }
      if nextPlaces.count == nextStatesFromWork.states.count {
        workCycle = CurrentCycle(places: nextPlaces,
                                 offsets: nextStatesFromWork.offsets,
                                 likelihood: nextStatesFromWork.likelihood,
                                 start: stateStart,
                                 timeDelta: nextStatesFromWork.current.updated.timeIntervalSince(stateStart))
      }
    }

    // TODO: Grabbing latest activity record doesn't seem to work.
    // Forcing a query won't work either since that method is async.
    // #287
    return FeatureProducerInput(date: now,
                                applicationState: instance.configuration.applicationStateProvider.state.value,
                                batteryState: instance.configuration.batteryStateProvider.state.value,
                                gpsLocationState: instance.locationState.currentState.value,
                                wifiLocationState: instance.wifiLocationState.currentState.value,
                                activity: instance.configuration.activityRecordProvider.activityRecords.last,
                                place: place,
                                trip: trip,
                                homeCycle: homeCycle,
                                workCycle: workCycle)
  }

}
