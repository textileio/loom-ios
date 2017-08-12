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
  func add(_ input: WifiRecord, association: String?) -> SketchUpdate<WifiLocation> {
    let location = WifiLocation(bssid: input.bssid, ssid: input.ssid, recordDate: input.recordDate, association: association)
    return self.add(location)
  }

  func add(_ input: WifiLocation) -> SketchUpdate<WifiLocation> {
    SetSDK.instance.notifier.displayNotification(title: "Wifi Add", body: input.ssid)
    // TODO, update the primary key
    var update = SketchUpdate<WifiLocation>()

    if let exists = find(byBSSID: input.bssid), let idx = wifiLocations.index(of: exists) {
      if exists.association == input.association {
        // simply update the time
        // UPDATE
        wifiLocations[idx].recordDate = input.recordDate
        update.changed.insert(wifiLocations[idx])
      } else if input.association != nil && exists.association == nil {
        // Given an input with a known Cluster but we've only ever seen it without before
        // MERGE
        update.added.insert(input)
        update.merged.append((input, exists))
        wifiLocations.remove(exists)
        update.removed.insert(exists)
        wifiLocations.insert(input)
      } else if input.association != nil, exists.association != nil {
        // We've seen this wifi at a different location in the past that still exists. For now, we'll just move it
        // Example, you move apartments and bring your router
        // TODO: not 100% certain the implications of this... need to experiment
        // REPLACE
        update.added.insert(input)
        wifiLocations.remove(exists)
        update.removed.insert(exists)
        wifiLocations.insert(input)
        print("added", input.association, "rem:", exists.association)
      }
    } else {
      // ADD
      wifiLocations.insert(input)
      update.added.insert(input)
    }
/*
    // TODO: Currently it will always just update to the latest observed location. check
    // This would also want to trigger a merge if the previous Association was empty and the new one is a Cluster!
    // if it has an association, just update it and move along
    // if it is new to an association, send out a merge downstream to combine all Wifi only based transitions
    // etc with the Cluster only based transitions into only Cluster based transitions
    // this wifi location will forever be that cluster for now

    // case where we've newly discovered the geo of a wifi, tell everything downstream that our id has changed

    if let association = input.association, let primary = find(byAssociation: association), let idx = wifiLocations.index(of: primary) {
      // Given an input with known Cluster assocation and we already knew that
      wifiLocations[idx].recordDate = input.recordDate

      // This line is suboptimal. It will just move the wifi to a new cluster association if that is every seen
      // not considered a merge, since the old records will be tied to an existing association still
      wifiLocations[idx].association = input.association
      update.changed.insert(wifiLocations[idx])
    } else if input.association == nil, let primary = find(byBSSID: input.bssid), let idx = wifiLocations.index(of: primary) {
      // Given an input without a known Cluster assocation and we've already seen that
      wifiLocations[idx].recordDate = input.recordDate
      update.changed.insert(wifiLocations[idx])
    } else if input.association != nil, let with = find(byBSSID: input.bssid) {
      // Given an input with a known Cluster but we've only ever seen it without before
      update.added.insert(input)
      update.merged.append((input, with))
      wifiLocations.remove(with)
      update.removed.insert(with)
      wifiLocations.insert(input)
    } else {
      wifiLocations.insert(input)
      update.added.insert(input)
    }
 */
    return update.distinct()
  }

  func merge(_ primaryId: String, withId: String) -> SketchUpdate<WifiLocation> {
    // TODO, update the primary key of second
    // TODO, if both exist and both have wifi connects, just drop the second, but don't pass drop signal down since  (id == association already) it would have already been passed by the Cluster merge
    var update = SketchUpdate<WifiLocation>()
    let with = find(byAssociation: withId)
    let primary = find(byAssociation: primaryId)

    if let primary = primary, let with = with {
      update.merged.append((primary, with))
      wifiLocations.remove(with)
      update.removed.insert(with)
    }
    else if let with = with, primary == nil {
      let new = WifiLocation(bssid: with.bssid, ssid: with.ssid, recordDate: with.recordDate, association: primaryId)
      update.removed.insert(with)
      wifiLocations.remove(with)
      update.added.insert(new)
      wifiLocations.insert(new)
    }
    // TODO: this shouldn't ever be run right now, check
    return update.distinct()
  }

  func remove(byAssociation association: String) -> SketchUpdate<WifiLocation> {
    var update = SketchUpdate<WifiLocation>()
    if let gone = wifiLocations.filter({$0.association == association}).first {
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
  func find(byAssociation association: String) -> WifiLocation? {
    return wifiLocations.filter{ $0.association == association }.first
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
