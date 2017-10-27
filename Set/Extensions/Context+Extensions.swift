import Foundation
import CoreLocation

extension Context {

  internal init?(name: String, value: Any) {
    if let bool = value as? Bool {
      switch name {
      case "any":
        guard bool else { return nil }
        self = .any
      case "onWifi":
        self = bool ? .onWifi : .notOnWifi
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
    case "tracked":
      guard let params = value as? [String : Any],
            let event = params["event"] as? String
        else { return nil }
      let conditionAny: [Any] = params["conditions"] as? [Any] ?? []
      let conditions = conditionAny.map { Condition(object: $0) }.flatMap { $0 }.map { $0! }
      self = .tracked(event: event, conditions: conditions)
    case "optimized":
      guard let params = value as? [String : Any],
            let event = params["event"] as? String
        else { return nil }
      self = .optimized(event: event)
    case "arrivedAt":
      guard let params = value as? [String : Any] else { return nil }
      let parsedType = Context.parsePlaceTypeJSON(params["type"])
      guard let type = parsedType.type else { return nil }
      let conditionAny: [Any] = params["conditions"] as? [Any] ?? []
      let conditions = conditionAny.map { Condition(object: $0) }.flatMap { $0 }.map { $0! }
      switch type {
      case "home":
        self = .arrivedAt(type: .home, conditions: conditions)
      case "work":
        self = .arrivedAt(type: .work, conditions: conditions)
      case "any":
        self = .arrivedAt(type: .any, conditions: conditions)
      case "location":
        guard let data = parsedType.data,
              let location = data["location"] as? [Double],
              location.count == 2
          else { return nil }
        self = .arrivedAt(type: .location(CLLocation(latitude: location[1],
                                                     longitude: location[0])),
                conditions: conditions)
      default:
        self = .arrivedAt(type: .labeled(type), conditions: conditions)
      }
    case "willArriveAt":
      guard let params = value as? [String : Any] else { return nil }
      let parsedType = Context.parsePlaceTypeJSON(params["type"])
      guard let type = parsedType.type else { return nil }
      let interval = TimeInterval(params["inFutureInterval"] as? Int ?? 0)
      switch type {
      case "home":
        self = .willArriveAt(type: .home, inFutureInterval: interval)
      case "work":
        self = .willArriveAt(type: .work, inFutureInterval: interval)
      case "any":
        self = .willArriveAt(type: .any, inFutureInterval: interval)
      case "location":
        guard let data = parsedType.data,
              let location = data["location"] as? [Double],
              location.count == 2
          else { return nil }
        self = .willArriveAt(type: .location(CLLocation(latitude: location[1],
                                                        longitude: location[0])),
                             inFutureInterval: interval)
      default:
        self = .willArriveAt(type: .labeled(type), inFutureInterval: interval)
      }
    case "departedFrom":
      guard let params = value as? [String : Any] else { return nil }
      let parsedType = Context.parsePlaceTypeJSON(params["type"])
      guard let type = parsedType.type else { return nil }
      let conditionAny: [Any] = params["conditions"] as? [Any] ?? []
      let conditions = conditionAny.map { Condition(object: $0) }.flatMap { $0 }.map { $0! }
      switch type {
      case "home":
        self = .departedFrom(type: .home, conditions: conditions)
      case "work":
        self = .departedFrom(type: .work, conditions: conditions)
      case "any":
        self = .departedFrom(type: .any, conditions: conditions)
      case "location":
        guard let data = parsedType.data,
              let location = data["location"] as? [Double],
              location.count == 2
          else { return nil }
        self = .departedFrom(type: .location(CLLocation(latitude: location[1],
                                                        longitude: location[0])),
                conditions: conditions)
      default:
        self = .departedFrom(type: .labeled(type), conditions: conditions)
      }
    case "notAtPlace":
      guard let params = value as? [String : Any] else { return nil }
      let parsedType = Context.parsePlaceTypeJSON(params["type"])
      guard let type = parsedType.type else { return nil }
      switch type {
      case "home":
        self = .notAtPlace(type: .home)
      case "work":
        self = .notAtPlace(type: .work)
      case "any":
        self = .notAtPlace(type: .any)
      case "location":
        guard let data = parsedType.data,
              let location = data["location"] as? [Double],
              location.count == 2
          else { return nil }
        self = .notAtPlace(type: .location(CLLocation(latitude: location[1], longitude: location[0])))
      default:
        self = .notAtPlace(type: .labeled(type))
      }
    case "atPlace":
      guard let params = value as? [String : Any] else { return nil }
      let parsedType = Context.parsePlaceTypeJSON(params["type"])
      guard let type = parsedType.type else { return nil }
      let conditionAny: [Any] = params["conditions"] as? [Any] ?? []
      let conditions = conditionAny.map { Condition(object: $0) }.flatMap { $0 }.map { $0! }
      switch type {
      case "home":
        self = .atPlace(type: .home, conditions: conditions)
      case "work":
        self = .atPlace(type: .work, conditions: conditions)
      case "any":
        self = .atPlace(type: .any, conditions: conditions)
      case "location":
        guard let data = parsedType.data,
              let location = data["location"] as? [Double],
              location.count == 2
          else { return nil }
        self = .atPlace(type: .location(CLLocation(latitude: location[1],
                                                   longitude: location[0])),
                conditions: conditions)
      default:
        self = .atPlace(type: .labeled(type), conditions: conditions)
      }
    case "onTrip":
      guard let params = value as? [String : Any],
            let typeRaw = params["type"] as? String,
            let type = TripType(rawValue: typeRaw)
        else { return nil }
      var fromPlace: PlaceType?
      let parsedFromType = Context.parsePlaceTypeJSON(params["from"])
      if let fromType = parsedFromType.type {
        switch fromType {
        case "home":
          fromPlace = .home
        case "work":
          fromPlace = .work
        case "any":
          fromPlace = .any
        case "location":
          guard let data = parsedFromType.data,
                let location = data["location"] as? [Double],
                location.count == 2
            else { break }
          fromPlace = .location(CLLocation(latitude: location[1],
                                           longitude: location[0]))
        default:
          fromPlace = .labeled(fromType)
        }
      }
      var toPlace: PlaceType?
      let parsedToType = Context.parsePlaceTypeJSON(params["to"])
      if let toType = parsedToType.type {
        switch toType {
        case "home":
          toPlace = .home
        case "work":
          toPlace = .work
        case "any":
          toPlace = .any
        case "location":
          guard let data = parsedToType.data,
                let location = data["location"] as? [Double],
                location.count == 2
            else { break }
          toPlace = .location(CLLocation(latitude: location[1],
                                         longitude: location[0]))
        default:
          toPlace = .labeled(toType)
        }
      }
      guard let from = fromPlace, let to = toPlace else { return nil }
      self = .onTrip(type: type, from: from, to: to)
    default:
      return nil
    }
  }

  fileprivate static func parsePlaceTypeJSON(_ object: Any?) -> (type: String?, data: [String : Any]?) {
    // Ugly but safest way here
    var type: String?
    var data: [String : Any]?
    if let str = object as? String {
      type = str
    } else if let dict = object as? [String : Any] {
      if dict.keys.contains("labeled") {
        type = "labeled"
      } else if dict.keys.contains("location") {
        type = "location"
      }
      data = dict
    }
    return (type, data)
  }

}
