import Foundation

internal final class WifiLocations: Sketch {
  typealias T = WifiLocation
  typealias C = WifiLocation

  /// Optional DAO
  let realmMapper: RealmMapper?
  /// String identifier
  var id: String
  /// Collection of occurence histograms
  var wifiLocations: Set<WifiLocation> = []
  /// For Hashable
  var hashValue: Int {
    return id.hashValue
  }

  init(realmMapper: RealmMapper? = nil) {
    self.id = UUID().uuidString
    self.realmMapper = realmMapper
    let wifiLocations = realmMapper?.realm.objects(RealmWifiLocation.self).map { WifiLocation(persisted: $0) } ?? []
    self.wifiLocations = Set(wifiLocations)
  }

  func add(event: WifiVisitEvent) -> SketchUpdate<WifiLocation> {
    guard case .arrive(let time) = event.action else {
      return SketchUpdate()
    }
    let location = WifiLocation(bssid: event.bssid, ssid: event.ssid, timestamp: time, clusterId: nil)
    return self.add(location)
  }

  func add(record: WifiRecord) -> SketchUpdate<WifiLocation> {
    let location = WifiLocation(bssid: record.bssid, ssid: record.ssid, timestamp: record.timestamp, clusterId: nil)
    return self.add(location)
  }

  func add(_ input: WifiLocation) -> SketchUpdate<WifiLocation> {
    var update = SketchUpdate<WifiLocation>()

    if let exists = find(byBSSID: input.bssid), let idx = wifiLocations.index(of: exists) {
      wifiLocations[idx].timestamp = input.timestamp
      update.changed.insert(wifiLocations[idx])
    } else {
      // ADD
      wifiLocations.insert(input)
      update.added.insert(input)
    }

    let distinct = update.distinct()
    realmMapper?.write(distinct)
    return distinct
  }

  func pair(records: (WifiRecord, WifiRecord)?) -> SketchUpdate<WifiLocation> {
    var update = SketchUpdate<WifiLocation>()
    guard let records = records else {
      return update
    }
    guard let first = find(byBSSID: records.0.bssid),
          let second = find(byBSSID: records.1.bssid),
          second.id != first.id, // already recorded
          (first.clusterId == nil || second.clusterId == nil) else { // always defer to location
      return update
    }

    let parent = second.clusterId != nil ? second : first
    let childCandidate = second.clusterId != nil ? first : second

    for child in wifiLocations.filter({ $0.id == childCandidate.id && $0.clusterId == nil }) {
      // migrate the child to having an id of the parent's id
      let newLocation = WifiLocation(bssid: child.bssid, ssid: child.ssid, timestamp: child.timestamp, clusterId: parent.clusterId, id: parent.id)
      update.added.insert(newLocation)
      update.merged.append((newLocation, child))
      wifiLocations.remove(child)
      update.removed.insert(child)
      wifiLocations.insert(newLocation)
    }

    let distinct = update.distinct()
    realmMapper?.write(distinct)
    return distinct
  }

  /// Merge WifiLocations by primary IDs. The only thing that causes merges are cluster merges
  /// of cluster_ids associated with bssids. Therefore, nobody but realm should listen to these results.
  ///
  /// - Parameters:
  ///   - primaryId: clusterId to keep
  ///   - withId: clusterId to drop
  /// - Returns: A sketchupdate
  func merge(_ primaryId: String, withId: String) {
    var update = SketchUpdate<WifiLocation>()
    let with = find(byAssociation: withId)
    let primary = find(byAssociation: primaryId)

    if let primary = primary, let with = with {
      /// not certain this is necesarry. if a hotspot drops in the woods and nobody is listening?
      update.merged.append((primary, with))
      update.removed.insert(with)
      wifiLocations.remove(with)
    } else if let with = with, primary == nil {
      let new = WifiLocation(bssid: with.bssid, ssid: with.ssid, timestamp: with.timestamp, clusterId: primaryId)
      /// location updates handle everything downstream, so just deal with it ourselves
      wifiLocations.insert(new)
      update.merged.insert((new, with), at: 0)
      update.removed.insert(with)
      wifiLocations.remove(with)
    }

    let distinct = update.distinct()
    realmMapper?.write(distinct)
  }

  /// Updates WifiLocations with new GPS paired wifi location
  /// this now only happens on new GPS point, so that wifi doesn't look at old
  /// checkin gps data and become incorrectly paired.
  /// similarly, when new gps data comes in, it asks for brand new bssid data
  ///
  /// - Parameters:
  ///   - cluster: The ID (or predicted parent) of the latest Cluster observed
  ///   - record: The latest bssid etc info of a connected wifi
  /// - Returns: SketchUpdate<WifiLocation>
  func add(clusterId: String, record: WifiRecord) -> SketchUpdate<WifiLocation> {
    var update = SketchUpdate<WifiLocation>()
    if let exists = find(byBSSID: record.bssid), wifiLocations.index(of: exists) != nil {
      let replacement = WifiLocation(bssid: exists.bssid,
                                     ssid: exists.ssid,
                                     timestamp: exists.timestamp,
                                     clusterId: clusterId)
      if exists.clusterId != nil, exists.clusterId != clusterId {
        // We've seen this wifi at a different location in the past that still exists. For now, we'll just move it
        // Example, you move apartments and bring your router
        // REPLACE
        update.added.insert(replacement)
        wifiLocations.remove(exists)
        update.removed.insert(exists)
        wifiLocations.insert(replacement)
      } else {
        update.added.insert(replacement)
        update.merged.append((replacement, exists))
        wifiLocations.remove(exists)
        update.removed.insert(exists)
        wifiLocations.insert(replacement)
      }
    } else {
      return self.add(record: record)
    }

    let distinct = update.distinct()
    realmMapper?.write(distinct)
    return distinct
  }

  func remove(byAssociation clusterId: String) {
    var update = SketchUpdate<WifiLocation>()
    if let gone = wifiLocations.filter({$0.clusterId == clusterId}).first {
      wifiLocations.remove(gone)
      update.removed.insert(gone)
    }

    let distinct = update.distinct()
    realmMapper?.write(distinct)
  }

  /**
   Finds the histogram with the given id.

   - Parameters:
   - byAssociation: Association identifier of Histogram to find

   - Returns: The histogram if found.
   */
  func find(byAssociation clusterId: String) -> WifiLocation? {
    return wifiLocations.filter{ $0.clusterId == clusterId }.first
  }
  func find(byBSSID bssid: String) -> WifiLocation? {
    return wifiLocations.filter{ $0.bssid == bssid }.first
  }
}

// MARK: Hashable

/// Hashable: Equal operator
func == (lhs: WifiLocations, rhs: WifiLocations) -> Bool {
  return lhs.id == rhs.id
}

/// Hashable: Not-equal operator
func != (lhs: WifiLocations, rhs: WifiLocations) -> Bool {
  return !(lhs.id == rhs.id)
}
