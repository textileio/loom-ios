import Foundation
import CoreLocation

internal final class FeatureManager {

  private let instance: SetSDK
  let state: FeatureState

  init(instance: SetSDK = SetSDK.instance) {
    self.instance = instance
    self.state = FeatureState(instance: instance)
  }

  func update(withTick tick: Tick) {
    state.update(getInput(withTick: tick))
  }

  func getInput(withTick tick: Tick) -> FeatureProducerInput {
    var place: CurrentPlace?
    var trip: CurrentTrip?

    // First, check location-enabled place and trip
    if instance.gpsVisits.enabledVariable.value {
      switch instance.gpsLocationState.currentState.value {

      case .place(let cluster, let begin, _):
        let labels = instance.labelsSketch.find(byAssociation: cluster.id).map { $0.text }
        place = CurrentPlace(id: cluster.id,
                             start: begin,
                             duration: instance.gpsLocationState.currentState.value.duration,
                             location: CLLocationCoordinate2D(latitude: cluster.median[1],
                                                              longitude: cluster.median[0]),
                             labels: labels)

      case .trip(let begin, let from, _):
        let mode = ActivityType.pimaryMode(activities: instance.gpsLocationState.tripMonitor.activities)
        let tripMode = TripMode(rawValue: mode.description)
        let startLabels = instance.labelsSketch.find(byAssociation: from.id).map { $0.text }
        var endId: String?
        var end: DatePrediction?
        var endLocation: CLLocationCoordinate2D?
        var endLabels: [String]?
        let currentNow = now
        if let next = getBestNext(fromDate: currentNow) {
          endId = next.stateId
          end = DatePrediction(currentNow.addingTimeInterval(next.offset), confidence: next.likelihood)
          if let nextCluster = instance.clustersSketch.find(byId: next.stateId) {
            endLocation = CLLocationCoordinate2D(latitude: nextCluster.median[1], longitude: nextCluster.median[0])
          }
          endLabels = instance.labelsSketch.find(byAssociation: next.stateId).map { $0.text }
        }
        trip = CurrentTrip(startId: from.id,
                           start: begin,
                           duration: instance.gpsLocationState.currentState.value.duration,
                           distance: instance.gpsLocationState.tripMonitor.distance,
                           mode: tripMode,
                           startLocation: CLLocationCoordinate2D(latitude: from.median[1],
                                                                 longitude: from.median[0]),
                           startLabels: startLabels,
                           endId: endId,
                           end: end,
                           endLocation: endLocation,
                           endLabels: endLabels)

      case .unknown:
        break
      }

      // Fallback to wifi-based place and trip
    } else {
      switch instance.wifiLocationState.currentState.value {

      case .place(let location, let begin, _):
        var coordinate: CLLocationCoordinate2D?
        if let clusterId = location.clusterId,
           let cluster = instance.clustersSketch.find(byId: clusterId) {
          coordinate = CLLocationCoordinate2D(latitude: cluster.median[1], longitude: cluster.median[0])
        }
        let labels = instance.labelsSketch.find(byAssociation: location.id).map { $0.text }
        place = CurrentPlace(id: location.id,
                             start: begin,
                             duration: instance.wifiLocationState.currentState.value.duration,
                             location: coordinate,
                             labels: labels)

      case .trip(let begin, let from, _):
        var coordinate: CLLocationCoordinate2D?
        if let clusterId = from.clusterId,
           let cluster = instance.clustersSketch.find(byId: clusterId) {
          coordinate = CLLocationCoordinate2D(latitude: cluster.median[1], longitude: cluster.median[0])
        }
        let startLabels = instance.labelsSketch.find(byAssociation: from.id).map { $0.text }
        trip = CurrentTrip(startId: from.id,
                           start: begin,
                           duration: instance.wifiLocationState.currentState.value.duration,
                           startLocation: coordinate,
                           startLabels: startLabels)

      case .unknown:
        break
      }
    }

    // Get latest home cycle
    let currentNow = now
    var homeCycle: CurrentCycle?
    if let nextStatesFromHome = instance.homeCyclesSketch.getAllNext(fromDate: currentNow) {
      var nextPlaces: [Place] = []
      for placeId in nextStatesFromHome.states {
        guard let cluster = instance.clustersSketch.find(byId: placeId) else {
          continue
        }
        let coordinate = CLLocationCoordinate2D(latitude: cluster.median[1], longitude: cluster.median[0])
        let labels = instance.labelsSketch.find(byAssociation: cluster.id).map { $0.text }
        nextPlaces.append(
          Place(id: cluster.id, location: coordinate, labels: labels)
        )
      }
      if nextPlaces.count == nextStatesFromHome.states.count {
        homeCycle = CurrentCycle(places: nextPlaces,
                                 offsets: nextStatesFromHome.offsets,
                                 likelihood: nextStatesFromHome.likelihood,
                                 from: currentNow)
      }
    }

    // Get latest work cycle
    var workCycle: CurrentCycle?
    if let nextStatesFromWork = instance.workCyclesSketch.getAllNext(fromDate: currentNow) {
      var nextPlaces: [Place] = []
      for placeId in nextStatesFromWork.states {
        guard let cluster = instance.clustersSketch.find(byId: placeId) else {
          continue
        }
        let coordinate = CLLocationCoordinate2D(latitude: cluster.median[1], longitude: cluster.median[0])
        let labels = instance.labelsSketch.find(byAssociation: cluster.id).map { $0.text }
        nextPlaces.append(
          Place(id: cluster.id, location: coordinate, labels: labels)
        )
      }
      if nextPlaces.count == nextStatesFromWork.states.count {
        workCycle = CurrentCycle(places: nextPlaces,
                                 offsets: nextStatesFromWork.offsets,
                                 likelihood: nextStatesFromWork.likelihood,
                                 from: currentNow)
      }
    }

    // Grab event name from tick type if exists
    var eventName: String?
    if case .customEvent(let name, _) = tick.type {
      eventName = name
    }

    return FeatureProducerInput(date: now,
                                applicationState: tick.applicationState,
                                batteryState: tick.batteryState,
                                gpsLocationState: instance.gpsLocationState.currentState.value,
                                wifiLocationState: instance.wifiLocationState.currentState.value,
                                activityType: tick.activityRecords.flatMap {
                                  ActivityType.pimaryMode(activities: $0)
                                },
                                eventName: eventName,
                                place: place,
                                trip: trip,
                                homeCycle: homeCycle,
                                workCycle: workCycle)
  }

  private func getBestNext(fromDate date: Date) -> (stateId: String, offset: Double, likelihood: Double, current: Cycle, predicted: Cycle)? {
    let homeCycleNext = instance.homeCyclesSketch.getNext(fromDate: date)
    let workCycleNext = instance.workCyclesSketch.getNext(fromDate: date)
    guard homeCycleNext != nil || workCycleNext != nil else {
      return nil
    }
    let homeCycleLikelihood = homeCycleNext?.likelihood ?? 0.0
    let workCycleLikelihood = workCycleNext?.likelihood ?? 0.0
    if homeCycleLikelihood > workCycleLikelihood {
      return homeCycleNext
    } else {
      return workCycleNext
    }
  }

}
