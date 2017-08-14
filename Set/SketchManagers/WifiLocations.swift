import Foundation
import RxSwift

class WifiLocations: Sketch {

  /// String identifier
  var id: String
  /// For Hashable
  var hashValue: Int {
    return id.hashValue
  }

  /// Collection of occurence histograms
  var wifiLocations: Set<WifiLocation>

  init(wifiLocations: Set<WifiLocation> = []) {
    self.id = UUID().uuidString
    self.wifiLocations = wifiLocations
  }

  // Helper function to merge WifiRecord and Cluster Association into a WifiLocation
  func add(_ input: WifiRecord, clusterId: String?) -> SketchUpdate<WifiLocation> {
    let location = WifiLocation(bssid: input.bssid, ssid: input.ssid, recordDate: input.recordDate, clusterId: clusterId)
    return self.add(location)
  }

  func add(_ input: WifiLocation) -> SketchUpdate<WifiLocation> {
    var update = SketchUpdate<WifiLocation>()

    if let exists = find(byBSSID: input.bssid), let idx = wifiLocations.index(of: exists) {
      if exists.clusterId == input.clusterId {
        // simply update the time
        // UPDATE
        wifiLocations[idx].recordDate = input.recordDate
        update.changed.insert(wifiLocations[idx])
      } else if let inputId = input.clusterId, exists.clusterId == nil {
        // Given an input with a known Cluster but we've only ever seen it without before
        // MERGE

        SetSDK.instance.notifier.displayNotification(title: "Wifi-Geo", body: input.ssid + " linked to " + inputId )

        update.added.insert(input)
        update.merged.append((input, exists))
        wifiLocations.remove(exists)
        update.removed.insert(exists)
        wifiLocations.insert(input)
      } else if input.clusterId != nil, exists.clusterId != nil {
        // We've seen this wifi at a different location in the past that still exists. For now, we'll just move it
        // Example, you move apartments and bring your router
        // REPLACE
        update.added.insert(input)
        wifiLocations.remove(exists)
        update.removed.insert(exists)
        wifiLocations.insert(input)
      }
    } else {
      // ADD
      wifiLocations.insert(input)
      update.added.insert(input)
    }
    return update.distinct()
  }

  func pair(first: WifiRecord, second: WifiRecord) -> SketchUpdate<WifiLocation> {
    var update = SketchUpdate<WifiLocation>()
    guard
      let first = find(byBSSID: first.bssid),
      let second = find(byBSSID: second.bssid),
      second.id != first.id, // already recorded
      (first.clusterId == nil || second.clusterId == nil) // always defer to location
      else { return update }

    let parent = second.clusterId != nil ? second : first
    let childCandidate = second.clusterId != nil ? first : second

    for child in wifiLocations.filter({ $0.id == childCandidate.id && $0.clusterId == nil }) {
      // migrate the child to having an id of the parent's id
      let newLocation = WifiLocation(bssid: child.bssid, ssid: child.ssid, recordDate: child.recordDate, clusterId: parent.clusterId, id: parent.id)
      update.added.insert(newLocation)
      update.merged.append((newLocation, child))
      wifiLocations.remove(child)
      update.removed.insert(child)
      wifiLocations.insert(newLocation)
    }
    return update
  }

  func merge(_ primaryId: String, withId: String) -> SketchUpdate<WifiLocation> {
    var update = SketchUpdate<WifiLocation>()
    let with = find(byAssociation: withId)
    let primary = find(byAssociation: primaryId)

    if let primary = primary, let with = with {
      update.merged.append((primary, with)) // not certain this is necesarry. if a hotspot drops in the woods and nobody is listening?
      wifiLocations.remove(with)
      update.removed.insert(with)
    }
    else if let with = with, primary == nil {
      let new = WifiLocation(bssid: with.bssid, ssid: with.ssid, recordDate: with.recordDate, clusterId: primaryId)
      update.removed.insert(with)
      wifiLocations.remove(with)
      update.added.insert(new)
      wifiLocations.insert(new)
    }
    return update.distinct()
  }

  func remove(byAssociation clusterId: String) -> SketchUpdate<WifiLocation> {
    var update = SketchUpdate<WifiLocation>()
    if let gone = wifiLocations.filter({$0.clusterId == clusterId}).first {
      wifiLocations.remove(gone)
      update.removed.insert(gone)
    }
    return update.distinct()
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
