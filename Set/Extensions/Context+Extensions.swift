import Foundation
import CoreLocation

extension Context {

  internal init?(name: String, value: Any) {
    if let bool = value as? Bool {
      switch name {
      case "onWifi":
        self = bool ? .onWifi : .notOnWifi
      case "onCell":
        self = bool ? .onCell : .notOnCell
      case "reachable":
        self = bool ? .reachable : .notReachable
      case "pluggedIn":
        self = bool ? .pluggedIn : .notPluggedIn
      case "moving":
        self = bool ? .moving : .notMoving
      case "walking":
        self = bool ? .walking : .notWalking
      case "running":
        self = bool ? .running : .notRunning
      case "cycling":
        self = bool ? .cycling : .notCycling
      case "automotive":
        self = bool ? .automotive : .notAutomotive
      case "weekend":
        self = bool ? .weekend : .notWeekend
      case "morning":
        self = bool ? .morning : .notMorning
      case "afternoon":
        self = bool ? .afternoon : .notAfternoon
      case "evening":
        self = bool ? .evening : .notEvening
      case "night":
        self = bool ? .night : .notNight
      case "foreground":
        self = bool ? .foreground : .background
      case "background":
        self = bool ? .background : .foreground
      default:
        return nil
      }
      return
    }
    switch name {
    case "any":
      self = .any
    case "arrivedAt":
      guard let params = value as? [String : Any],
            let typeOuter = params["type"] as? [String: Any],
            let typeRaw = typeOuter["type"] as? String,
            let normalityRaw = params["normality"] as? String,
            let normality = TimeNormality(rawValue: normalityRaw)
        else { return nil }
      switch typeRaw {
      case "home":
        self = .arrivedAt(type: .home, normality: normality)
      case "work":
        self = .arrivedAt(type: .work, normality: normality)
      case "any":
        self = .arrivedAt(type: .any, normality: normality)
      case "location":
        guard let location = typeOuter["location"] as? [Double],
              location.count == 2
          else { return nil }
        self = .arrivedAt(type: .location(location: CLLocation(latitude: location[1],
                                                               longitude: location[0])),
                          normality: normality)
      default:
        return nil
      }
    case "departedFrom":
      guard let params = value as? [String : Any],
            let typeOuter = params["type"] as? [String: Any],
            let typeRaw = typeOuter["type"] as? String,
            let normalityRaw = params["normality"] as? String,
            let normality = TimeNormality(rawValue: normalityRaw)
        else { return nil }
      switch typeRaw {
      case "home":
        self = .departedFrom(type: .home, normality: normality)
      case "work":
        self = .departedFrom(type: .work, normality: normality)
      case "any":
        self = .departedFrom(type: .any, normality: normality)
      case "location":
        guard let location = typeOuter["location"] as? [Double],
              location.count == 2
          else { return nil }
        self = .departedFrom(type: .location(location: CLLocation(latitude: location[1],
                                                                  longitude: location[0])),
                             normality: normality)
      default:
        return nil
      }
    case "atPlace":
      guard let params = value as? [String : Any],
            let typeOuter = params["type"] as? [String: Any],
            let typeRaw = typeOuter["type"] as? String,
            let timeNormalityRaw = params["timeNormality"] as? String,
            let timeNormality = TimeNormality(rawValue: timeNormalityRaw),
            let durationNormalityRaw = params["durationNormality"] as? String,
            let durationNormality = DurationNormality(rawValue: durationNormalityRaw)
        else { return nil }
      switch typeRaw {
      case "home":
        self = .atPlace(type: .home, timeNormality: timeNormality, durationNormality: durationNormality)
      case "work":
        self = .atPlace(type: .work, timeNormality: timeNormality, durationNormality: durationNormality)
      case "any":
        self = .atPlace(type: .any, timeNormality: timeNormality, durationNormality: durationNormality)
      case "location":
        guard let location = typeOuter["location"] as? [Double],
              location.count == 2
          else { return nil }
        self = .atPlace(type: .location(location: CLLocation(latitude: location[1],
                                                             longitude: location[0])),
                        timeNormality: timeNormality, durationNormality: durationNormality)
      default:
        return nil
      }
    case "onTrip":
      guard let params = value as? [String : Any],
            let typeRaw = params["type"] as? String,
            let type = TripType(rawValue: typeRaw)
        else { return nil }
      var fromPlace: PlaceType?
      if let fromTypeOuter = params["from"] as? [String : Any],
         let fromTypeRaw = fromTypeOuter["type"] as? String {
        switch fromTypeRaw {
        case "home":
          fromPlace = .home
        case "work":
          fromPlace = .work
        case "any":
          fromPlace = .any
        case "location":
          guard let location = fromTypeOuter["location"] as? [Double],
                location.count == 2
            else { break }
          fromPlace = .location(location: CLLocation(latitude: location[1],
                                                     longitude: location[0]))
        default: break
        }
      }
      var toPlace: PlaceType?
      if let toTypeOuter = params["to"] as? [String : Any],
         let toTypeRaw = toTypeOuter["type"] as? String {
        switch toTypeRaw {
        case "home":
          toPlace = .home
        case "work":
          toPlace = .work
        case "any":
          toPlace = .any
        case "location":
          guard let location = toTypeOuter["location"] as? [Double],
                location.count == 2
            else { break }
          toPlace = .location(location: CLLocation(latitude: location[1],
                                                   longitude: location[0]))
        default: break
        }
      }
      guard let from = fromPlace, let to = toPlace else { return nil }
      self = .onTrip(type: type, from: from, to: to)
    default:
      return nil
    }
  }

}
