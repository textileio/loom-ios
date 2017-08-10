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

  func check() {}
  func new() {}

  // Helper function to merge WifiRecord and Cluster Association into a WifiLocation
  func add(_ input: WifiRecord, association: String?) -> SketchUpdate<WifiLocation> {
    let location = WifiLocation(id: input.id, bssid: input.bssid, ssid: input.ssid, recordDate: input.recordDate, association: association)
    return self.add(location)
  }

  func add(_ input: WifiLocation) -> SketchUpdate<WifiLocation> {
    // TODO, update the primary key
    var update = SketchUpdate<WifiLocation>()

    if let idx = wifiLocations.index(of: input) {
      wifiLocations[idx].recordDate = input.recordDate
      // TODO: Currently it will always just update to the latest observed location. check
      // This would also want to trigger a merge if the previous Association was empty and the new one is a Cluster!
      // if it has an association, just update it and move along
      // if it is new to an association, send out a merge downstream to combine all Wifi only based transitions
      // etc with the Cluster only based transitions into only Cluster based transitions
      // this wifi location will forever be that cluster for now
      wifiLocations[idx].association = input.association
      update.changed.insert(wifiLocations[idx])
    } else {
      wifiLocations.insert(input)
      update.added.insert(input)
    }
    return update.distinct()
  }

  func merge(_ primaryId: String, withId: String, kmax: Int? = nil) -> SketchUpdate<WifiLocation> {
    // TODO, update the primary key
    var update = SketchUpdate<WifiLocation>()
    guard
      let with = find(byAssociation: withId),
      let primary = find(byAssociation: primaryId)
    else {
      return update
    }
    // TODO: this shouldn't ever be run right now, check 
    update.merged.append((primary, with))
    update.changed.insert(primary)
    wifiLocations.remove(with)
    update.removed.insert(with)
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
