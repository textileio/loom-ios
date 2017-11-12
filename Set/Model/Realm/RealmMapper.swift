import Foundation
import CoreLocation
import RealmSwift
import CoreMotion

internal protocol Persistable {
  associatedtype PersistableType: Object
  var persistableRepresentation: PersistableType { get }
  init(persisted: PersistableType)
  func delete(persisted: PersistableType)
}

extension UserInfo: Persistable {

  internal init(persisted: RealmUserInfo) {
    self.init(deviceToken: persisted.deviceToken, lastSeen: persisted.lastSeen, motionActivityEnabled: persisted.motionActivityEnabled, userName: persisted.userName)
  }

  internal var persistableRepresentation: RealmUserInfo {
    let model = RealmUserInfo()
    model.deviceToken = deviceToken
    model.lastSeen = lastSeen
    model.motionActivityEnabled = motionActivityEnabled
    model.userName = userName
    return model
  }

  internal func delete(persisted: RealmUserInfo) {
    persisted.realm?.delete(persisted)
  }
}

extension WifiLocation: Persistable {

  internal convenience init(persisted: RealmWifiLocation) {
    self.init(bssid: persisted.bssid, ssid: persisted.ssid, recordDate: persisted.recordDate, clusterId: persisted.clusterId, id: persisted.id, locationId: persisted.locationId)
  }

  internal var persistableRepresentation: RealmWifiLocation {
    let location = RealmWifiLocation()
    location.id = id
    location.bssid = bssid
    location.ssid = ssid
    location.recordDate = recordDate
    location.clusterId = clusterId
    location.locationId = locationId
    return location
  }

  internal func delete(persisted: RealmWifiLocation) {
    persisted.realm?.delete(persisted)
  }
}

extension Label: Persistable {

  internal convenience init(persisted: RealmLabel) {
    self.init(text: persisted.text, association: persisted.association, id: persisted.id)
  }

  internal var persistableRepresentation: RealmLabel {
    let label = RealmLabel()
    label.id = id
    label.text = text
    label.association = association
    label.updated = updated
    label.created = created
    return label
  }

  internal func delete(persisted: RealmLabel) {
    persisted.realm?.delete(persisted)
  }
}

extension WifiRecord: Persistable {

  internal init(persisted: RealmWifiRecord) {
    self.init(bssid: persisted.bssid, ssid: persisted.ssid, recordDate: persisted.recordDate)
  }

  internal var persistableRepresentation: RealmWifiRecord {
    let record = RealmWifiRecord()
    record.key = key
    record.bssid = bssid
    record.ssid = ssid
    record.recordDate = recordDate
    return record
  }

  internal func delete(persisted: RealmWifiRecord) {
    persisted.realm?.delete(persisted)
  }
}

extension Cluster: Persistable {

  internal convenience init(persisted: RealmPlace) {
    self.init(center: [persisted.medianX, persisted.medianY],
              createdAt: persisted.createdAt,
              lastUpdate: persisted.lastUpdate,
              id: persisted.id)
    count = persisted.count
    mass = persisted.mass
    rawMedian = [persisted.rawMedianX, persisted.rawMedianY]
    neighborId = persisted.neighborId == "" ? nil : persisted.neighborId
    distToNeighbor = persisted.distToNeighbor
    predictedParent = persisted.predictedParent
    variance = [persisted.varianceX, persisted.varianceY]
    latestPointCovariance = persisted.latestPointCovariance
  }

  internal var persistableRepresentation: RealmPlace {
    let model = RealmPlace()
    model.id = id
    model.count = count
    model.mass = mass
    model.medianX = median[0]
    model.medianY = median[1]
    model.rawMedianX = rawMedian[0]
    model.rawMedianY = rawMedian[1]
    model.neighborId = neighborId ?? ""
    model.distToNeighbor = distToNeighbor
    model.createdAt = createdAt
    model.lastUpdate = lastUpdate
    model.predictedParent = predictedParent
    model.varianceX = variance[0]
    model.varianceY = variance[1]
    model.latestPointCovariance = latestPointCovariance
    return model
  }

  internal func delete(persisted: RealmPlace) {
    persisted.realm?.delete(persisted)
  }
}

extension Transition: Persistable {

  internal convenience init(persisted: RealmTransition) {
    self.init(leftId: persisted.leftId, rightId: persisted.rightId, between: persisted.between, lastObserved: persisted.lastObserved, parentId: persisted.parentId, id: persisted.id)
    count = persisted.count
  }

  internal var persistableRepresentation: RealmTransition {
    let model = RealmTransition()
    model.id = id
    model.leftId = leftId
    model.rightId = rightId
    model.count = count
    model.lastObserved = lastObserved
    model.parentId = parentId
    model.between = between
    return model
  }

  internal func delete(persisted: RealmTransition) {
    persisted.realm?.delete(persisted)
  }
}

extension Cycle: Persistable {

  internal convenience init(persisted: RealmCycle) {
    let parsedStates = try? JSONSerialization.jsonObject(with: persisted.states, options: [])
    let states: [String]? = parsedStates as? [String]

    let parsedOffsets = try? JSONSerialization.jsonObject(with: persisted.offsets, options: [])
    let offsets: [Double]? = parsedOffsets as? [Double]

    self.init(association: persisted.association,
              initialAssociation: persisted.initialAssociation,
              observations: persisted.observations,
              states: states ?? [],
              offsets: offsets ?? [],
              created: persisted.created,
              duration: persisted.duration,
              closed: persisted.closed,
              updated: persisted.updated,
              weekdays: persisted.weekdays,
              weekends: persisted.weekends,
              id: persisted.id)
  }

  internal var persistableRepresentation: RealmCycle {
    let statesData: Data? = try? JSONSerialization.data(withJSONObject: states, options: [])
    let offsetsData: Data? = try? JSONSerialization.data(withJSONObject: offsets, options: [])
    let model = RealmCycle()
    model.id = id
    model.association = association
    model.initialAssociation = initialAssociation
    model.observations = observations
    model.states = statesData ?? Data()
    model.offsets = offsetsData ?? Data()
    model.duration = duration
    model.closed = closed
    model.updated = updated
    model.created = created
    model.weekends = weekends
    model.weekdays = weekdays
    return model
  }

  internal func delete(persisted: RealmCycle) {
    persisted.realm?.delete(persisted)
  }
}

extension Histogram: Persistable {

  internal convenience init(persisted: RealmHistogram) {
    let bins = persisted.realm?.objects(RealmBin.self)
      .filter("parentId == %@", persisted.id)
      .map { Bin(persisted: $0) } ?? [Bin]()
    let type = Histogram.ContainerType(rawValue: persisted.type) ?? .occurrences
    self.init(id: persisted.id, association: persisted.association, kmax: persisted.kmax, isWeighted: persisted.isWeighted, isGrowable: persisted.isGrowable, bins: bins, type: type)
    timeZone = TimeZone(identifier: persisted.timeZone)!
    domainMin = persisted.domainMin
    domainMax = persisted.domainMax
  }

  internal var persistableRepresentation: RealmHistogram {
    let model = RealmHistogram()
    model.id = id
    model.association = association
    model.kmax = kmax
    model.domainMin = domainMin
    model.domainMax = domainMax
    model.isWeighted = isWeighted
    model.isGrowable = isGrowable
    model.type = type.rawValue
    model.timeZone = timeZone.identifier
    return model
  }

  internal func delete(persisted: RealmHistogram) {
    persisted.realm?.delete(persisted)
  }
}

extension Bin: Persistable {

  internal convenience init(persisted: RealmBin) {
    self.init(center: persisted.center, count: persisted.count, parentId: persisted.parentId, id: persisted.id)
    bucketId = persisted.bucketId
  }

  internal var persistableRepresentation: RealmBin {
    let model = RealmBin()
    model.id = id
    model.center = center
    model.count = count
    model.bucketId = bucketId
    model.parentId = parentId
    return model
  }

  internal func delete(persisted: RealmBin) {
    persisted.realm?.delete(persisted)
  }
}

extension Feature: Persistable {

  internal init(persisted: RealmFeature) {
    var header: [String]?
    if let parsedHeader = try? JSONSerialization.jsonObject(with: persisted.header, options: []) {
      header = parsedHeader as? [String]
    }
    var vector: [Double]?
    if let parsedVector = try? JSONSerialization.jsonObject(with: persisted.vector, options: []) {
      vector = parsedVector as? [Double]
    }
    self.init(id: persisted.id,
              name: persisted.name,
              created: persisted.created,
              header: header ?? [],
              vector: vector ?? [],
              version: persisted.version,
              association: persisted.association)
  }

  internal var persistableRepresentation: RealmFeature {
    let headerData: Data? = try? JSONSerialization.data(withJSONObject: header, options: [])
    let vectorData: Data? = try? JSONSerialization.data(withJSONObject: vector, options: [])
    let model = RealmFeature()
    model.id = id
    model.name = name
    model.created = created
    model.header = headerData ?? Data()
    model.vector = vectorData ?? Data()
    model.version = version
    model.association = association
    return model
  }

  internal func delete(persisted: RealmFeature) {
    persisted.realm?.delete(persisted)
  }
}

extension FeatureCollection: Persistable {

  internal init(persisted: RealmFeatureCollection) {
    self.init(id: persisted.id,
              features: persisted.features.map { Feature(persisted: $0) },
              created: persisted.created)
  }

  internal var persistableRepresentation: RealmFeatureCollection {
    let model = RealmFeatureCollection()
    model.features += features.map { $0.persistableRepresentation }
    model.created = created
    model.id = id
    return model
  }

  internal func delete(persisted: RealmFeatureCollection) {
    persisted.features.forEach { feature in
      feature.realm?.delete(feature)
    }
    persisted.realm?.delete(persisted)
  }
}

extension InterpreterLog: Persistable {

  internal init(persisted: RealmInterpreterLog) {
    var validationData: [Double]?
    if let persistedValidationData = persisted.validationData,
       let parsedValidationData = try? JSONSerialization.jsonObject(with: persistedValidationData, options: []) {
      validationData = parsedValidationData as? [Double]
    }
    self.init(id: persisted.id,
              name: persisted.name,
              created: persisted.created,
              input: FeatureCollection(persisted: persisted.input!),
              output: persisted.output != nil ? Feature(persisted: persisted.output!): nil,
              validationData: validationData,
              validated: persisted.validated,
              correction: persisted.correction != nil ? Feature(persisted: persisted.correction!): nil)
  }

  internal var persistableRepresentation: RealmInterpreterLog {
    var validationDataData: Data?
    if let validationData = validationData {
      validationDataData = try? JSONSerialization.data(withJSONObject: validationData, options: [])
    }
    let model = RealmInterpreterLog()
    model.id = id
    model.name = name
    model.created = created
    model.input = input.persistableRepresentation
    model.output = output?.persistableRepresentation
    model.validationData = validationDataData
    model.validated = validated
    model.correction = correction?.persistableRepresentation
    return model
  }

  internal func delete(persisted: RealmInterpreterLog) {
    if let input = persisted.input {
      input.features.forEach { feature in
        feature.realm?.delete(feature)
      }
      input.realm?.delete(input)
    }
    if let output = persisted.output {
      output.realm?.delete(output)
    }
    if let correction = persisted.correction {
      correction.realm?.delete(correction)
    }
    persisted.realm?.delete(persisted)
  }
}

extension EventContextData: Persistable {

  internal init(persisted: RealmEventContextData) {
    var eventCollection: [String: [[Double]]]?
    if let persistedEvents = persisted.contexts,
       let parsedEvents = try? JSONSerialization.jsonObject(with: persistedEvents, options: []) {
      eventCollection = parsedEvents as? [String: [[Double]]]
    }
    self.init(contexts: eventCollection, version: persisted.version)
  }

  internal var persistableRepresentation: RealmEventContextData {
    var eventData: Data?
    if let eventCollection = contexts {
      eventData = try? JSONSerialization.data(withJSONObject: eventCollection, options: [])
    }
    let model = RealmEventContextData()
    model.contexts = eventData
    model.version = version
    return model
  }

  internal func delete(persisted: RealmEventContextData) {
    persisted.realm?.delete(persisted)
  }
}

extension LayerData: Persistable {

  internal init(persisted: RealmLayerData) {
    var weights: [[Double]]?
    if let persistedWeights = persisted.weights,
       let parsedWeights = try? JSONSerialization.jsonObject(with: persistedWeights, options: []) {
      weights = parsedWeights as? [[Double]]
    }
    self.init(name: persisted.name,
              id: persisted.id,
              weights: weights,
              order: persisted.order,
              version: persisted.version)
  }

  internal var persistableRepresentation: RealmLayerData {
    var weightsData: Data?
    if let weights = weights {
      weightsData = try? JSONSerialization.data(withJSONObject: weights, options: [])
    }
    let model = RealmLayerData()
    model.id = id
    model.name = name
    model.weights = weightsData
    model.order = order
    model.version = version
    return model
  }

  internal func delete(persisted: RealmLayerData) {
    persisted.realm?.delete(persisted)
  }
}

extension OptimizerData: Persistable {

  internal init(persisted: RealmOptimizerData) {
    var cache: [[[[Double]]]]?
    if let parsedCache = try? JSONSerialization.jsonObject(with: persisted.cache, options: []) {
      cache = parsedCache as? [[[[Double]]]]
    }
    self.init(name: persisted.name,
              iterations: persisted.iterations,
              cache: cache ?? [],
              version: persisted.version)
  }

  internal var persistableRepresentation: RealmOptimizerData {
    let cacheData: Data? = try? JSONSerialization.data(withJSONObject: cache, options: [])
    let model = RealmOptimizerData()
    model.name = name
    model.iterations = iterations
    model.cache = cacheData ?? Data()
    model.version = version
    return model
  }

  internal func delete(persisted: RealmOptimizerData) {
    persisted.realm?.delete(persisted)
  }
}

extension GPSTripSummary: Persistable {

  internal init(persisted: RealmGPSTripSummary) {
    self.init(previousDwell: persisted.previousDwell.flatMap { GPSDwellSummary(persisted: $0) },
              beginTimestamp: persisted.beginTimestamp,
              beginPlace: Cluster(persisted: persisted.beginPlace ?? RealmPlace()),
              endTimestamp: persisted.endTimestamp,
              endPlace: Cluster(persisted: persisted.endPlace ?? RealmPlace()),
              route: [], // TODO: figure out how to persist this with core data
              distance: persisted.distance,
              primaryMode: ActivityType.from(int: persisted.primaryMode))
  }

  internal var persistableRepresentation: RealmGPSTripSummary {
    let model = RealmGPSTripSummary()
    model.previousDwell = previousDwell.flatMap { $0.persistableRepresentation }
    model.beginTimestamp = beginTimestamp
    model.beginPlace = beginPlace.persistableRepresentation
    model.endTimestamp = endTimestamp
    model.endPlace = endPlace.persistableRepresentation
    model.distance = distance
    model.primaryMode = primaryMode.rawValue
    return model
  }

  internal func delete(persisted: RealmGPSTripSummary) {
    persisted.realm?.delete(persisted)
  }
}

extension GPSDwellSummary: Persistable {

  internal init(persisted: RealmGPSDwellSummary) {
    self.init(beginTimestamp: persisted.beginTimestamp,
              place: Cluster(persisted: persisted.place ?? RealmPlace()),
              endTimestamp: persisted.endTimestamp)
  }

  internal var persistableRepresentation: RealmGPSDwellSummary {
    let model = RealmGPSDwellSummary()
    model.beginTimestamp = beginTimestamp
    model.place = place.persistableRepresentation
    model.endTimestamp = endTimestamp
    return model
  }

  internal func delete(persisted: RealmGPSDwellSummary) {
    persisted.realm?.delete(persisted)
  }
}

extension WifiVisitEvent: Persistable {

  internal init(persisted: RealmWifiVisitsEvent) {
    var action: VisitAction
    if persisted.event == VisitAction.arriveValue {
      action = .arrive(time: persisted.timestamp)
    } else {
      action = .depart(arrivalTime: persisted.secondaryTimestamp, departureTime: persisted.timestamp)
    }
    self.init(id: persisted.id, action: action, bssid: persisted.bssid, ssid: persisted.ssid)
  }

  internal var persistableRepresentation: RealmWifiVisitsEvent {
    let model = RealmWifiVisitsEvent()
    model.bssid = bssid
    model.ssid = ssid
    model.event = action.eventType
    model.timestamp = action.primaryTimestamp
    model.secondaryTimestamp = action.secondaryTimestamp
    return model
  }

  internal func delete(persisted: RealmWifiVisitsEvent) {
    persisted.realm?.delete(persisted)
  }
}

extension WifiTripSummary: Persistable {

  internal init(persisted: RealmWifiTripSummary) {
    self.init(previousDwell: persisted.previousDwell.flatMap { WifiDwellSummary(persisted: $0) },
              beginTimestamp: persisted.beginTimestamp,
              beginLocation: WifiLocation(persisted: persisted.beginLocation ?? RealmWifiLocation()),
              endTimestamp: persisted.endTimestamp,
              endLocation: WifiLocation(persisted: persisted.endLocation ?? RealmWifiLocation()))
  }

  internal var persistableRepresentation: RealmWifiTripSummary {
    let model = RealmWifiTripSummary()
    model.previousDwell = previousDwell.flatMap { $0.persistableRepresentation }
    model.beginTimestamp = beginTimestamp
    model.beginLocation = beginLocation.persistableRepresentation
    model.endTimestamp = endTimestamp
    model.endLocation = endLocation.persistableRepresentation
    return model
  }

  internal func delete(persisted: RealmWifiTripSummary) {
    persisted.realm?.delete(persisted)
  }
}

extension WifiDwellSummary: Persistable {

  internal init(persisted: RealmWifiDwellSummary) {
    self.init(beginTimestamp: persisted.beginTimestamp,
              location: WifiLocation(persisted: persisted.location ?? RealmWifiLocation()),
              endTimestamp: persisted.endTimestamp)
  }

  internal var persistableRepresentation: RealmWifiDwellSummary {
    let model = RealmWifiDwellSummary()
    model.beginTimestamp = beginTimestamp
    model.location = location.persistableRepresentation
    model.endTimestamp = endTimestamp
    return model
  }

  internal func delete(persisted: RealmWifiDwellSummary) {
    persisted.realm?.delete(persisted)
  }
}

extension ActivityRecord: Persistable {

  internal init(persisted: RealmActivityRecord) {
    self.init(
      id: persisted.id,
      stationary: persisted.stationary,
      walking: persisted.walking,
      running: persisted.running,
      automotive: persisted.automotive,
      cycling: persisted.cycling,
      unknown: persisted.unknown,
      timestamp: persisted.timestamp,
      confidence: CMMotionActivityConfidence(rawValue: persisted.confidence)!)
  }

  internal var persistableRepresentation: RealmActivityRecord {
    let model = RealmActivityRecord()
    model.id = id
    model.stationary = stationary
    model.walking = walking
    model.running = running
    model.automotive = automotive
    model.cycling = cycling
    model.unknown = unknown
    model.timestamp = timestamp
    model.confidence = confidence.rawValue
    return model
  }

  internal func delete(persisted: RealmActivityRecord) {
    persisted.realm?.delete(persisted)
  }
}

extension GPSLocationState.State: Persistable {

  internal init(persisted: RealmState) {
    switch persisted.type {
    case "place":
      let tripSummary = persisted.tripSummary.flatMap { GPSTripSummary(persisted: $0) }
      self = .place(cluster: Cluster(persisted: persisted.cluster ?? RealmPlace()), begin: persisted.begin ?? now, tripSummary: tripSummary)
    case "trip":
      let dwellSummary = persisted.dwellSummary.flatMap { GPSDwellSummary(persisted: $0) }
      self = .trip(begin: persisted.begin ?? now, from: Cluster(persisted: persisted.cluster ?? RealmPlace()), dwellSummary: dwellSummary)
    default:
      self = .unknown
    }
  }

  internal var persistableRepresentation: RealmState {
    let model = RealmState()
    model.begin = begin
    switch self {
    case let .place(cluster, _, tripSummary):
      model.type = "place"
      model.cluster = cluster.persistableRepresentation
      model.tripSummary = tripSummary.flatMap { $0.persistableRepresentation }
    case let .trip(_, from, dwellSummary):
      model.type = "trip"
      model.cluster = from.persistableRepresentation
      model.dwellSummary = dwellSummary.flatMap { $0.persistableRepresentation }
    case .unknown:
      model.type = "unknown"
    }
    return model
  }

  internal func delete(persisted: RealmState) {
    if let tripSummary = persisted.tripSummary {
      persisted.realm?.delete(tripSummary)
    }
    if let dwellSummary = persisted.dwellSummary {
      persisted.realm?.delete(dwellSummary)
    }
    persisted.realm?.delete(persisted)
  }
}

extension WifiLocationState.WifiState: Persistable {

  internal init(persisted: RealmWifiState) {
    switch persisted.type {
    case "wifi_place":
      let tripSummary = persisted.tripSummary.flatMap { WifiTripSummary(persisted: $0) }
      self = .place(location: WifiLocation(persisted: persisted.location ?? RealmWifiLocation()), begin: persisted.begin ?? now, tripSummary: tripSummary)
    case "wifi_trip":
      let dwellSummary = persisted.dwellSummary.flatMap { WifiDwellSummary(persisted: $0) }
      self = .trip(begin: persisted.begin ?? now, from: WifiLocation(persisted: persisted.location ?? RealmWifiLocation()), dwellSummary: dwellSummary)
    default:
      self = .unknown
    }
  }

  internal var persistableRepresentation: RealmWifiState {
    let model = RealmWifiState()
    model.begin = begin
    switch self {
    case let .place(location, _, tripSummary):
      model.type = "wifi_place"
      model.location = location.persistableRepresentation
      model.tripSummary = tripSummary.flatMap { $0.persistableRepresentation }
    case let .trip(_, from, dwellSummary):
      model.type = "wifi_trip"
      model.location = from.persistableRepresentation
      model.dwellSummary = dwellSummary.flatMap { $0.persistableRepresentation }
    case .unknown:
      model.type = "unknown"
    }
    return model
  }

  internal func delete(persisted: RealmWifiState) {
    if let tripSummary = persisted.tripSummary {
      persisted.realm?.delete(tripSummary)
    }
    if let dwellSummary = persisted.dwellSummary {
      persisted.realm?.delete(dwellSummary)
    }
    persisted.realm?.delete(persisted)
  }
}

extension Bounds: Persistable {

  internal init(persisted: RealmBounds) {
    switch persisted.type {
    case "unknown":
      self = .unknown
    case "past":
      self = .past(start: persisted.start ?? now, end: persisted.end ?? now)
    case "current":
      var endPrediction: DatePrediction?
      if let end = persisted.end {
        endPrediction = DatePrediction(end, window: persisted.endWindow, confidence: persisted.endConfidence)
      }
      self = .current(start: persisted.start ?? now, end: endPrediction)
    case "future":
      var startPrediction: DatePrediction?
      if let start = persisted.start {
        startPrediction = DatePrediction(start, window: persisted.startWindow, confidence: persisted.startConfidence)
      }
      var endPrediction: DatePrediction?
      if let end = persisted.end {
        endPrediction = DatePrediction(end, window: persisted.endWindow, confidence: persisted.endConfidence)
      }
      self = .future(start: startPrediction, end: endPrediction)
    default:
      self = .unknown
    }
  }

  internal var persistableRepresentation: RealmBounds {
    let model = RealmBounds()
    switch self {
    case .unknown:
      model.type = "unknown"
    case let .past(start, end):
      model.type = "past"
      model.start = start
      model.end = end
    case let .current(start, end):
      model.type = "current"
      model.start = start
      if let end = end {
        model.end = end.date
        model.endWindow = end.window
        model.endConfidence = end.confidence
      }
    case let .future(start, end):
      model.type = "future"
      if let start = start {
        model.start = start.date
        model.startWindow = start.window
        model.startConfidence = start.confidence
      }
      if let end = end {
        model.end = end.date
        model.endWindow = end.window
        model.endConfidence = end.confidence
      }
    }
    return model
  }

  internal func delete(persisted: RealmBounds) {
    persisted.realm?.delete(persisted)
  }
}

extension State {
  
  internal static func baseState(persisted: RealmContextState) -> ContextState {
    let bounds: Bounds = persisted.bounds.flatMap { Bounds(persisted: $0) } ?? .unknown
    return ContextState(name: persisted.name,
                        bounds: bounds,
                        confidence: persisted.confidence)
  }

  internal var basePersistableRepresentation: RealmContextState {
    let model = RealmContextState()
    model.name = name
    model.bounds = bounds.persistableRepresentation
    model.confidence = confidence
    return model
  }

}

extension ContextState: Persistable {

  internal init(persisted: RealmContextState) {
    self = ContextState.baseState(persisted: persisted)
  }

  internal var persistableRepresentation: RealmContextState {
    let model = RealmContextState()
    let baseModel = basePersistableRepresentation
    model.name = baseModel.name
    model.bounds = baseModel.bounds
    model.bounds?.id = model.name
    model.confidence = baseModel.confidence
    return model
  }

  internal func delete(persisted: RealmContextState) {
    if let bounds = persisted.bounds {
      bounds.realm?.delete(bounds)
    }
    persisted.realm?.delete(persisted)
  }
}

extension PlaceContextState: Persistable {

  internal init(persisted: RealmPlaceContextState) {
    let base = ContextState.baseState(persisted: persisted)
    var location: CLLocationCoordinate2D?
    if persisted.placeLocationX != 0 && persisted.placeLocationY != 0 {
      location = CLLocationCoordinate2D(latitude: persisted.placeLocationY, longitude:  persisted.placeLocationX)
    }
    var labels: [String] = []
    if let persistedLabels = persisted.placeLabel {
      labels = persistedLabels.split(separator: ",").map { String($0) }
    }
    let place = Place(id: persisted.placeId,
                      location: location,
                      labels: labels)
    self.init(name: base.name, bounds: base.bounds, confidence: base.confidence, place: place)
  }

  internal var persistableRepresentation: RealmPlaceContextState {
    let model = RealmPlaceContextState()
    let baseModel = basePersistableRepresentation
    model.name = baseModel.name
    model.bounds = baseModel.bounds
    model.bounds?.id = model.name
    model.confidence = baseModel.confidence
    model.placeId = place.id
    if place.labels.count > 0 {
      model.placeLabel = place.labels.joined(separator: ",")
    }
    model.placeLocationX = place.location?.longitude ?? 0
    model.placeLocationY = place.location?.latitude ?? 0
    return model
  }

  internal func delete(persisted: RealmPlaceContextState) {
    if let bounds = persisted.bounds {
      bounds.realm?.delete(bounds)
    }
    persisted.realm?.delete(persisted)
  }
}

extension TripContextState: Persistable {

  internal init(persisted: RealmTripContextState) {
    let base = ContextState.baseState(persisted: persisted)
    var startLabels: [String] = []
    if let persistedStartLabels = persisted.startLabel {
      startLabels = persistedStartLabels.split(separator: ",").map { String($0) }
    }
    let start = Place(id: persisted.startId,
                      location: CLLocationCoordinate2D(latitude: persisted.startLocationY,
                                                       longitude: persisted.startLocationX),
                      labels: startLabels)
    var end: Place?
    if let endId = persisted.endId {
      var endLabels: [String] = []
      if let persistedEndLabels = persisted.endLabel {
        endLabels = persistedEndLabels.split(separator: ",").map { String($0) }
      }
      end = Place(id: endId,
                  location: CLLocationCoordinate2D(latitude: persisted.endLocationY,
                                                   longitude: persisted.endLocationX),
                  labels: endLabels)
    }
    var tripLabels: [String] = []
    if let persistedTripLabels = persisted.tripLabel {
      tripLabels = persistedTripLabels.split(separator: ",").map { String($0) }
    }
    let trip = Trip(id: persisted.tripId,
                    start: start,
                    end: end,
                    distance: persisted.tripDistance,
                    mode: TripMode.from(string: persisted.tripMode),
                    labels: tripLabels)
    self.init(name: base.name, bounds: base.bounds, confidence: base.confidence, trip: trip)
  }

  internal var persistableRepresentation: RealmTripContextState {
    let model = RealmTripContextState()
    let baseModel = basePersistableRepresentation
    model.name = baseModel.name
    model.bounds = baseModel.bounds
    model.bounds?.id = model.name
    model.confidence = baseModel.confidence
    model.tripId = trip.id
    model.tripMode = trip.mode.rawValue
    model.tripDistance = trip.distance
    if trip.labels.count > 0 {
      model.tripLabel = trip.labels.joined(separator: ",")
    }
    model.startId = trip.start.id
    model.startLocationX = trip.start.location?.longitude ?? 0
    model.startLocationY = trip.start.location?.latitude ?? 0
    if trip.start.labels.count > 0 {
      model.startLabel = trip.start.labels.joined(separator: ",")
    }
    model.endId = trip.end?.id
    model.endLocationX = trip.end?.location?.longitude ?? 0
    model.endLocationY = trip.end?.location?.latitude ?? 0
    if let end = trip.end, end.labels.count > 0 {
      model.endLabel = end.labels.joined(separator: ",")
    }
    return model
  }

  internal func delete(persisted: RealmTripContextState) {
    if let bounds = persisted.bounds {
      bounds.realm?.delete(bounds)
    }
    persisted.realm?.delete(persisted)
  }
}

extension ContextStateCollection: Persistable {

  internal convenience init(persisted: RealmContextStateCollection) {
    self.init(id: persisted.id,
              created: persisted.created,
              arrival: persisted.arrival.flatMap { PlaceContextState.init(persisted: $0) },
              earlyArrival: persisted.earlyArrival.flatMap { PlaceContextState.init(persisted: $0) },
              normalArrival: persisted.normalArrival.flatMap { PlaceContextState.init(persisted: $0) },
              lateArrival: persisted.lateArrival.flatMap { PlaceContextState.init(persisted: $0) },
              arrivedAtRarely: persisted.arrivedAtRarely.flatMap { PlaceContextState.init(persisted: $0) },
              arrivedAtSometimes: persisted.arrivedAtSometimes.flatMap { PlaceContextState.init(persisted: $0) },
              arrivedAtOften: persisted.arrivedAtOften.flatMap { PlaceContextState.init(persisted: $0) },
              departure: persisted.departure.flatMap { PlaceContextState.init(persisted: $0) },
              earlyDeparture: persisted.earlyDeparture.flatMap { PlaceContextState.init(persisted: $0) },
              normalDeparture: persisted.normalDeparture.flatMap { PlaceContextState.init(persisted: $0) },
              lateDeparture: persisted.lateDeparture.flatMap { PlaceContextState.init(persisted: $0) },
              departedFromRarely: persisted.departedFromRarely.flatMap { PlaceContextState.init(persisted: $0) },
              departedFromSometimes: persisted.departedFromSometimes.flatMap { PlaceContextState.init(persisted: $0) },
              departedFromOften: persisted.departedFromOften.flatMap { PlaceContextState.init(persisted: $0) },
              atPlace: persisted.atPlace.flatMap { PlaceContextState.init(persisted: $0) },
              atPlaceEarly: persisted.atPlaceEarly.flatMap { PlaceContextState.init(persisted: $0) },
              atPlaceNormalTime: persisted.atPlaceNormalTime.flatMap { PlaceContextState.init(persisted: $0) },
              atPlaceLate: persisted.atPlaceLate.flatMap { PlaceContextState.init(persisted: $0) },
              atPlaceNormalDuration: persisted.atPlaceNormalDuration.flatMap { PlaceContextState.init(persisted: $0) },
              atPlaceLonger: persisted.atPlaceLonger.flatMap { PlaceContextState.init(persisted: $0) },
              atPlaceRarely: persisted.atPlaceRarely.flatMap { PlaceContextState.init(persisted: $0) },
              atPlaceSometimes: persisted.atPlaceSometimes.flatMap { PlaceContextState.init(persisted: $0) },
              atPlaceOften: persisted.atPlaceOften.flatMap { PlaceContextState.init(persisted: $0) },
              onTrip: persisted.onTrip.flatMap { TripContextState.init(persisted: $0) },
              onWifi: persisted.onWifi.flatMap { ContextState.init(persisted: $0) },
              pluggedIn: persisted.pluggedIn.flatMap { ContextState.init(persisted: $0) },
              stationary: persisted.stationary.flatMap { ContextState.init(persisted: $0) },
              moving: persisted.moving.flatMap { ContextState.init(persisted: $0) },
              walking: persisted.walking.flatMap { ContextState.init(persisted: $0) },
              running: persisted.running.flatMap { ContextState.init(persisted: $0) },
              cycling: persisted.cycling.flatMap { ContextState.init(persisted: $0) },
              automotive: persisted.automotive.flatMap { ContextState.init(persisted: $0) },
              weekend: persisted.weekend.flatMap { ContextState.init(persisted: $0) },
              morning: persisted.morning.flatMap { ContextState.init(persisted: $0) },
              afternoon: persisted.afternoon.flatMap { ContextState.init(persisted: $0) },
              evening: persisted.evening.flatMap { ContextState.init(persisted: $0) },
              night: persisted.night.flatMap { ContextState.init(persisted: $0) },
              foreground: persisted.foreground.flatMap { ContextState.init(persisted: $0) },
              background: persisted.background.flatMap { ContextState.init(persisted: $0) })
  }

  internal var persistableRepresentation: RealmContextStateCollection {
    let model = RealmContextStateCollection()
    model.id = id
    model.created = created
    model.arrival = arrival.flatMap { $0.persistableRepresentation }
    model.earlyArrival = earlyArrival.flatMap { $0.persistableRepresentation }
    model.normalArrival = normalArrival.flatMap { $0.persistableRepresentation }
    model.lateArrival = lateArrival.flatMap { $0.persistableRepresentation }
    model.arrivedAtRarely = arrivedAtRarely.flatMap { $0.persistableRepresentation }
    model.arrivedAtSometimes = arrivedAtSometimes.flatMap { $0.persistableRepresentation }
    model.arrivedAtOften = arrivedAtOften.flatMap { $0.persistableRepresentation }
    model.departure = departure.flatMap { $0.persistableRepresentation }
    model.earlyDeparture = earlyDeparture.flatMap { $0.persistableRepresentation }
    model.normalDeparture = normalDeparture.flatMap { $0.persistableRepresentation }
    model.lateDeparture = lateDeparture.flatMap { $0.persistableRepresentation }
    model.departedFromRarely = departedFromRarely.flatMap { $0.persistableRepresentation }
    model.departedFromSometimes = departedFromSometimes.flatMap { $0.persistableRepresentation }
    model.departedFromOften = departedFromOften.flatMap { $0.persistableRepresentation }
    model.atPlace = atPlace.flatMap { $0.persistableRepresentation }
    model.atPlaceEarly = atPlaceEarly.flatMap { $0.persistableRepresentation }
    model.atPlaceNormalTime = atPlaceNormalTime.flatMap { $0.persistableRepresentation }
    model.atPlaceLate = atPlaceLate.flatMap { $0.persistableRepresentation }
    model.atPlaceNormalDuration = atPlaceNormalDuration.flatMap { $0.persistableRepresentation }
    model.atPlaceLonger = atPlaceLonger.flatMap { $0.persistableRepresentation }
    model.atPlaceRarely = atPlaceRarely.flatMap { $0.persistableRepresentation }
    model.atPlaceSometimes = atPlaceSometimes.flatMap { $0.persistableRepresentation }
    model.atPlaceOften = atPlaceOften.flatMap { $0.persistableRepresentation }
    model.onTrip = onTrip.flatMap { $0.persistableRepresentation }
    model.onWifi = onWifi.flatMap { $0.persistableRepresentation }
    model.pluggedIn = pluggedIn.flatMap { $0.persistableRepresentation }
    model.stationary = stationary.flatMap { $0.persistableRepresentation }
    model.moving = moving.flatMap { $0.persistableRepresentation }
    model.walking = walking.flatMap { $0.persistableRepresentation }
    model.running = running.flatMap { $0.persistableRepresentation }
    model.cycling = cycling.flatMap { $0.persistableRepresentation }
    model.automotive = automotive.flatMap { $0.persistableRepresentation }
    model.weekend = weekend.flatMap { $0.persistableRepresentation }
    model.morning = morning.flatMap { $0.persistableRepresentation }
    model.afternoon = afternoon.flatMap { $0.persistableRepresentation }
    model.evening = evening.flatMap { $0.persistableRepresentation }
    model.night = night.flatMap { $0.persistableRepresentation }
    model.foreground = foreground.flatMap { $0.persistableRepresentation }
    model.background = background.flatMap { $0.persistableRepresentation }
    return model
  }

  internal func delete(persisted: RealmContextStateCollection) {
    persisted.realm?.delete(persisted)
  }
}

extension Condition: Persistable {

  internal init(persisted: RealmCondition) {
    switch persisted.type {
    case "any":
      self = .any
    case "anyTime":
      self = .anyTime
    case "normalTime":
      self = .normalTime
    case "earlierThanNormal":
      self = .earlierThanNormal
    case "laterThanNormal":
      self = .laterThanNormal
    case "anyDuration":
      self = .anyDuration
    case "normalDuration":
      self = .normalDuration
    case "longerThanNormal":
      self = .longerThanNormal
    case "anyFrequency":
      self = .anyFrequency
    case "lowFrequency":
      self = .lowFrequency
    case "mediumFrequency":
      self = .mediumFrequency
    case "highFrequency":
      self = .highFrequency
    case "lessThan":
      self = .lessThan(count: persisted.count, inPastInterval: persisted.interval)
    case "lessThanOrEqualTo":
      self = .lessThanOrEqualTo(count: persisted.count, inPastInterval: persisted.interval)
    case "equalTo":
      self = .equalTo(count: persisted.count, inPastInterval: persisted.interval)
    case "greaterThanOrEqualTo":
      self = .greaterThanOrEqualTo(count: persisted.count, inPastInterval: persisted.interval)
    case "greaterThan":
      self = .greaterThan(count: persisted.count, inPastInterval: persisted.interval)
    default:
      self = .any
    }
  }

  internal var persistableRepresentation: RealmCondition {
    let model = RealmCondition()
    switch self {
    case .any:
      model.type = "any"
    case .anyTime:
      model.type = "anyTime"
    case .normalTime:
      model.type = "normalTime"
    case .earlierThanNormal:
      model.type = "earlierThanNormal"
    case .laterThanNormal:
      model.type = "laterThanNormal"
    case .anyDuration:
      model.type = "anyDuration"
    case .normalDuration:
      model.type = "normalDuration"
    case .longerThanNormal:
      model.type = "longerThanNormal"
    case .anyFrequency:
      model.type = "anyFrequency"
    case .lowFrequency:
      model.type = "lowFrequency"
    case .mediumFrequency:
      model.type = "mediumFrequency"
    case .highFrequency:
      model.type = "highFrequency"
    case let .lessThan(count, interval):
      model.type = "lessThan"
      model.count = count
      model.interval = interval
    case let .lessThanOrEqualTo(count, interval):
      model.type = "lessThanOrEqualTo"
      model.count = count
      model.interval = interval
    case let .equalTo(count, interval):
      model.type = "equalTo"
      model.count = count
      model.interval = interval
    case let .greaterThanOrEqualTo(count, interval):
      model.type = "greaterThanOrEqualTo"
      model.count = count
      model.interval = interval
    case let .greaterThan(count, interval):
      model.type = "greaterThan"
      model.count = count
      model.interval = interval
    }
    return model
  }

  internal func delete(persisted: RealmCondition) {
    persisted.realm?.delete(persisted)
  }
}

extension Context: Persistable {

  internal init(persisted: RealmContext) {
    let conditions: [Condition] = persisted.conditions.map { Condition(persisted: $0) }
    switch persisted.typeA {
    case "any":
      self = .any
    case "tracked":
      self = .tracked(event: persisted.typeA, conditions: conditions)
    case "optimized":
      self = .optimized(event: persisted.typeA)
    case "arrivedAt":
      switch persisted.typeB {
      case "home":
        self = .arrivedAt(type: .home, conditions: conditions)
      case "work":
        self = .arrivedAt(type: .work, conditions: conditions)
      case "any":
        self = .arrivedAt(type: .any, conditions: conditions)
      case "location":
        let location = CLLocation(latitude: persisted.locationAY, longitude: persisted.locationAX)
        self = .arrivedAt(type: .location(location), conditions: conditions)
      default:
        self = .arrivedAt(type: .labeled(persisted.typeB), conditions: conditions)
      }
    case "willArriveAt":
      switch persisted.typeB {
      case "home":
        self = .willArriveAt(type: .home, inFutureInterval: persisted.intervalA)
      case "work":
        self = .willArriveAt(type: .work, inFutureInterval: persisted.intervalA)
      case "any":
        self = .willArriveAt(type: .any, inFutureInterval: persisted.intervalA)
      case "location":
        let location = CLLocation(latitude: persisted.locationAY, longitude: persisted.locationAX)
        self = .willArriveAt(type: .location(location), inFutureInterval: persisted.intervalA)
      default:
        self = .willArriveAt(type: .labeled(persisted.typeB), inFutureInterval: persisted.intervalA)
      }
    case "departedFrom":
      switch persisted.typeB {
      case "home":
        self = .departedFrom(type: .home, conditions: conditions)
      case "work":
        self = .departedFrom(type: .work, conditions: conditions)
      case "any":
        self = .departedFrom(type: .any, conditions: conditions)
      case "location":
        let location = CLLocation(latitude: persisted.locationAY, longitude: persisted.locationAX)
        self = .departedFrom(type: .location(location), conditions: conditions)
      default:
        self = .departedFrom(type: .labeled(persisted.typeB), conditions: conditions)
      }
    case "notAtPlace":
      switch persisted.typeB {
      case "home":
        self = .notAtPlace(type: .home)
      case "work":
        self = .notAtPlace(type: .work)
      case "any":
        self = .notAtPlace(type: .any)
      case "location":
        let location = CLLocation(latitude: persisted.locationAY, longitude: persisted.locationAX)
        self = .notAtPlace(type: .location(location))
      default:
        self = .notAtPlace(type: .labeled(persisted.typeB))
      }
    case "atPlace":
      switch persisted.typeB {
      case "home":
        self = .atPlace(type: .home, conditions: conditions)
      case "work":
        self = .atPlace(type: .work, conditions: conditions)
      case "any":
        self = .atPlace(type: .any, conditions: conditions)
      case "location":
        let location = CLLocation(latitude: persisted.locationAY, longitude: persisted.locationAX)
        self = .atPlace(type: .location(location), conditions: conditions)
      default:
        self = .atPlace(type: .labeled(persisted.typeB), conditions: conditions)
      }
    case "onTrip":
      var fromPlace: PlaceType?
      switch persisted.typeC {
      case "home":
        fromPlace = .home
      case "work":
        fromPlace = .work
      case "any":
        fromPlace = .any
      case "location":
        fromPlace = .location(CLLocation(latitude: persisted.locationAY, longitude: persisted.locationAX))
      default:
        fromPlace = .labeled(persisted.typeC)
      }
      var toPlace: PlaceType?
      switch persisted.typeD {
      case "home":
        toPlace = .home
      case "work":
        toPlace = .work
      case "any":
        toPlace = .any
      case "location":
        toPlace = .location(CLLocation(latitude: persisted.locationBY, longitude: persisted.locationBX))
      default:
        toPlace = .labeled(persisted.typeD)
      }
      if let tripType = TripType(rawValue: persisted.typeB),
         let from = fromPlace,
         let to = toPlace {
        self = .onTrip(type: tripType, from: from, to: to)
      } else {
        self = .any
      }
    case "onWifi":
      self = .onWifi
    case "notOnWifi":
      self = .notOnWifi
    case "pluggedIn":
      self = .pluggedIn
    case "notPluggedIn":
      self = .notPluggedIn
    case "moving":
      self = .moving
    case "notMoving":
      self = .notMoving
    case "walking":
      self = .walking
    case "notWalking":
      self = .notWalking
    case "running":
      self = .running
    case "notRunning":
      self = .notRunning
    case "cycling":
      self = .cycling
    case "notCycling":
      self = .notCycling
    case "automotive":
      self = .automotive
    case "notAutomotive":
      self = .notAutomotive
    case "weekend":
      self = .weekend
    case "notWeekend":
      self = .notWeekend
    case "morning":
      self = .morning
    case "notMorning":
      self = .notMorning
    case "afternoon":
      self = .afternoon
    case "notAfternoon":
      self = .notAfternoon
    case "evening":
      self = .evening
    case "notEvening":
      self = .notEvening
    case "night":
      self = .night
    case "notNight":
      self = .notNight
    case "foreground":
      self = .foreground
    case "background":
      self = .background
    default:
      self = .any
    }
  }

  internal var persistableRepresentation: RealmContext {
    let model = RealmContext()
    switch self {
    case .any:
      model.typeA = "any"
    case let .tracked(event, _):
      model.typeA = event
    case let .optimized(event):
      model.typeA = event
    case let .arrivedAt(type, _):
      model.typeA = "arrivedAt"
      switch type {
      case .home:
        model.typeB = "home"
      case .work:
        model.typeB = "work"
      case .any:
        model.typeB = "any"
      case .labeled(let label):
        model.typeB = label
      case .location(let location):
        model.typeB = "location"
        model.locationAX = location.coordinate.longitude
        model.locationAY = location.coordinate.latitude
      }
    case let .willArriveAt(type, interval):
      model.typeA = "willArriveAt"
      switch type {
      case .home:
        model.typeB = "home"
      case .work:
        model.typeB = "work"
      case .any:
        model.typeB = "any"
      case .labeled(let label):
        model.typeB = label
      case .location(let location):
        model.typeB = "location"
        model.locationAX = location.coordinate.longitude
        model.locationAY = location.coordinate.latitude
      }
      model.intervalA = interval
    case let .departedFrom(type, _):
      model.typeA = "departedFrom"
      switch type {
      case .home:
        model.typeB = "home"
      case .work:
        model.typeB = "work"
      case .any:
        model.typeB = "any"
      case .labeled(let label):
        model.typeB = label
      case .location(let location):
        model.typeB = "location"
        model.locationAX = location.coordinate.longitude
        model.locationAY = location.coordinate.latitude
      }
    case let .notAtPlace(type):
      model.typeA = "notAtPlace"
      switch type {
      case .home:
        model.typeB = "home"
      case .work:
        model.typeB = "work"
      case .any:
        model.typeB = "any"
      case .labeled(let label):
        model.typeB = label
      case .location(let location):
        model.typeB = "location"
        model.locationAX = location.coordinate.longitude
        model.locationAY = location.coordinate.latitude
      }
    case let .atPlace(type, _):
      model.typeA = "atPlace"
      switch type {
      case .home:
        model.typeB = "home"
      case .work:
        model.typeB = "work"
      case .any:
        model.typeB = "any"
      case .labeled(let label):
        model.typeB = label
      case .location(let location):
        model.typeB = "location"
        model.locationAX = location.coordinate.longitude
        model.locationAY = location.coordinate.latitude
      }
    case let .onTrip(type, from, to):
      model.typeA = "onTrip"
      model.typeB = type.rawValue
      switch from {
      case .home:
        model.typeC = "home"
      case .work:
        model.typeC = "work"
      case .any:
        model.typeC = "any"
      case .labeled(let label):
        model.typeC = label
      case .location(let location):
        model.typeC = "location"
        model.locationAX = location.coordinate.longitude
        model.locationAY = location.coordinate.latitude
      }
      switch to {
      case .home:
        model.typeD = "home"
      case .work:
        model.typeD = "work"
      case .any:
        model.typeD = "any"
      case .labeled(let label):
        model.typeD = label
      case .location(let location):
        model.typeD = "location"
        model.locationBX = location.coordinate.longitude
        model.locationBY = location.coordinate.latitude
      }
    case .onWifi:
      model.typeA = "onWifi"
    case .notOnWifi:
      model.typeA = "notOnWifi"
    case .pluggedIn:
      model.typeA = "pluggedIn"
    case .unplugged, .notPluggedIn:
      model.typeA = "notPluggedIn"
    case .moving:
      model.typeA = "moving"
    case .notMoving:
      model.typeA = "notMoving"
    case .walking:
      model.typeA = "walking"
    case .notWalking:
      model.typeA = "notWalking"
    case .running:
      model.typeA = "running"
    case .notRunning:
      model.typeA = "notRunning"
    case .cycling:
      model.typeA = "cycling"
    case .notCycling:
      model.typeA = "notCycling"
    case .automotive:
      model.typeA = "automotive"
    case .notAutomotive:
      model.typeA = "notAutomotive"
    case .weekend, .notWeekday:
      model.typeA = "weekend"
    case .weekday, .notWeekend:
      model.typeA = "notWeekend"
    case .morning:
      model.typeA = "morning"
    case .notMorning:
      model.typeA = "notMorning"
    case .afternoon:
      model.typeA = "afternoon"
    case .notAfternoon:
      model.typeA = "notAfternoon"
    case .evening:
      model.typeA = "evening"
    case .notEvening:
      model.typeA = "notEvening"
    case .night:
      model.typeA = "night"
    case .notNight:
      model.typeA = "notNight"
    case .foreground:
      model.typeA = "foreground"
    case .background:
      model.typeA = "background"
    }
    return model
  }

  internal func delete(persisted: RealmContext) {
    persisted.realm?.delete(persisted)
    persisted.conditions.forEach { $0.realm?.delete($0) }
  }
}

extension ContextHandler: Persistable {

  internal init(persisted: RealmContextHandler) {
    let context: [Context] = persisted.context.map { Context(persisted: $0) }
    let timing: EventTiming = persisted.delay > 0 ?
      .after(delay: EventDelay.nearestCeil(toDelay: persisted.delay)) : .upon
    self.init(id: persisted.id,
              context: context,
              timing: timing,
              type: ContextHandlerType(rawValue: persisted.type) ?? .all,
              remote: persisted.remote,
              updated: persisted.updated,
              start: persisted.start,
              matchCount: persisted.matchCount,
              notifyStartAfter: persisted.notifyStartAfter)
  }

  internal var persistableRepresentation: RealmContextHandler {
    let model = RealmContextHandler()
    model.id = id
    let contextList = List<RealmContext>()
    for (i, entry) in context.enumerated() {
      let model = entry.persistableRepresentation
      let modelId = id + "-" + String(i)
      model.id = modelId
      switch entry {
      case .tracked(_, let conditions):
        model.conditions = persistableConditions(from: conditions, parentId: modelId)
      case .arrivedAt(_, let conditions):
        model.conditions = persistableConditions(from: conditions, parentId: modelId)
      case .departedFrom(_, let conditions):
        model.conditions = persistableConditions(from: conditions, parentId: modelId)
      case .atPlace(_, let conditions):
        model.conditions = persistableConditions(from: conditions, parentId: modelId)
      default:
        break
      }
      contextList.append(model)
    }
    model.context = contextList
    switch timing {
    case .upon:
      model.delay = 0
    case .after(let delay):
      model.delay = delay.rawValue
    }
    model.type = type.rawValue
    model.remote = remote
    model.updated = updated
    model.start = start
    model.matchCount = matchCount
    model.notifyStartAfter = notifyStartAfter
    return model
  }

  internal func delete(persisted: RealmContextHandler) {
    persisted.context.forEach { $0.realm?.delete($0) }
    persisted.realm?.delete(persisted)
  }
}

private func persistableConditions(from conditions: [Condition], parentId: String) -> List<RealmCondition> {
  let list = List<RealmCondition>()
  for (i, entry) in conditions.enumerated() {
    let model = entry.persistableRepresentation
    model.id = parentId + "-" + String(i)
    list.append(model)
  }
  return list
}

extension ContextEvent: Persistable {

  internal init(persisted: RealmContextEvent) {
    let bounds: Bounds = persisted.bounds.flatMap { Bounds(persisted: $0) } ?? .unknown
    let eventType: EventType
    switch persisted.type {
    case "start":
      eventType = .start(bounds: bounds)
    case "end":
      eventType = .end(bounds: bounds)
    default:
      eventType = .data(bounds: bounds)
    }
    var info: [String : [String : Any]] = [:]
    if let persistedInfo = try? JSONSerialization.jsonObject(with: persisted.info, options: []),
       let parsedInfo = persistedInfo as? [String : [String : Any]] {
      info = parsedInfo
    }
    self.init(id: persisted.id, type: eventType, handlerId: persisted.handlerId, created: persisted.created, info: info)
  }

  internal var persistableRepresentation: RealmContextEvent {
    let infoData: Data? = try? JSONSerialization.data(withJSONObject: info, options: [])
    let model = RealmContextEvent()
    model.id = id
    model.handlerId = handlerId
    model.created = created
    switch type {
    case .start(let bounds):
      model.type = "start"
      model.bounds = bounds.persistableRepresentation
    case .end(let bounds):
      model.type = "end"
      model.bounds = bounds.persistableRepresentation
    case .data(let bounds):
      model.type = "data"
      model.bounds = bounds.persistableRepresentation
    }
    model.bounds?.id = model.id
    model.info = infoData ?? Data()
    return model
  }

  internal func delete(persisted: RealmContextEvent) {
    if let bounds = persisted.bounds {
      bounds.realm?.delete(bounds)
    }
    persisted.realm?.delete(persisted)
  }
}

internal struct RealmMapper {
  let realm: Realm
  let persistant: Bool

  init(realm: Realm, persistant: Bool) {
    self.realm = realm
    self.persistant = persistant
  }

  func write<C>(_ persistable: C) where C: Persistable {
    guard persistant else { return }
    try! realm.write {
      realm.add(persistable.persistableRepresentation, update: true)
    }
  }

  func write<C>(_ persistables: [C]) where C: Persistable {
    guard persistant else { return }
    try! realm.write {
      for persistable in persistables {
        realm.add(persistable.persistableRepresentation, update: true)
      }
    }
  }

  func write<C>(_ update: SketchUpdate<C>) where C: Persistable {
    guard persistant else { return }
    try! realm.write {
      update.changed.forEach { view in
        realm.add(view.persistableRepresentation, update: true)
      }
      update.removed.forEach { view in
        let predicate = NSPredicate(format: "id = %@", view.id)
        realm.objects(C.PersistableType.self).filter(predicate).forEach {
          view.delete(persisted: $0)
        }
      }
      update.added.forEach { view in
        realm.add(view.persistableRepresentation, update: true)
      }
    }
  }

  func write<C>(_ updates: [SketchUpdate<C>]) where C: Persistable {
    guard persistant else { return }
    try! realm.write {
      for update in updates {
        update.changed.forEach { view in
          realm.add(view.persistableRepresentation, update: true)
        }
        update.removed.forEach { view in
          let predicate = NSPredicate(format: "id = %@", view.id)
          realm.objects(C.PersistableType.self).filter(predicate).forEach {
            view.delete(persisted: $0)
          }
        }
        update.added.forEach { view in
          realm.add(view.persistableRepresentation, update: true)
        }
      }
    }
  }

  func write<C, D>(_ update: (SketchUpdate<C>, SketchUpdate<D>)) where C: Persistable, D: Persistable {
    guard persistant else { return }
    try! realm.write {
      update.0.changed.forEach { view in
        realm.add(view.persistableRepresentation, update: true)
      }
      update.1.changed.forEach { view in
        realm.add(view.persistableRepresentation, update: true)
      }
      update.0.removed.forEach { view in
        let predicate = NSPredicate(format: "id = %@", view.id)
        realm.objects(C.PersistableType.self).filter(predicate).forEach {
          view.delete(persisted: $0)
        }
      }
      update.1.removed.forEach { view in
        let predicate = NSPredicate(format: "id = %@", view.id)
        realm.objects(D.PersistableType.self).filter(predicate).forEach {
          view.delete(persisted: $0)
        }
      }
      update.0.added.forEach { view in
        realm.add(view.persistableRepresentation, update: true)
      }
      update.1.added.forEach { view in
        realm.add(view.persistableRepresentation, update: true)
      }
    }
  }

  func write<C, D>(_ updates: [(SketchUpdate<C>, SketchUpdate<D>)]) where C: Persistable, D: Persistable {
    guard persistant else { return }
    try! realm.write {
      for update in updates {
        update.0.changed.forEach { view in
          realm.add(view.persistableRepresentation, update: true)
        }
        update.1.changed.forEach { view in
          realm.add(view.persistableRepresentation, update: true)
        }
        update.0.removed.forEach { view in
          let predicate = NSPredicate(format: "id = %@", view.id)
          realm.objects(C.PersistableType.self).filter(predicate).forEach {
            view.delete(persisted: $0)
          }
        }
        update.1.removed.forEach { view in
          let predicate = NSPredicate(format: "id = %@", view.id)
          realm.objects(D.PersistableType.self).filter(predicate).forEach {
            view.delete(persisted: $0)
          }
        }
        update.0.added.forEach { view in
          realm.add(view.persistableRepresentation, update: true)
        }
        update.1.added.forEach { view in
          realm.add(view.persistableRepresentation, update: true)
        }
      }
    }
  }

}

// Used to avoid the "Realm already in a write transaction" Exception
// e.g., a SyncAction is created, the change notification fires off
// before (!) the write transaction completes, and as a result we delete
// it. Only seen during a test where the stubbed sync request return immediately.
// https://github.com/realm/realm-cocoa/issues/4511#issuecomment-270962198
extension Realm {
  func safeWrite(_ block: (() throws -> Void)) throws {
    if isInWriteTransaction {
      try block()
    } else {
      try write(block)
    }
  }
}
