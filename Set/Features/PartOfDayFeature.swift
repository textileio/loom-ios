import Foundation
import RxSwift

/// Part of day
internal final class PartOfDayFeature: FeatureProducer {

  internal enum Value: Int, CustomStringConvertible, EncodableEnum {
    case morning
    case afternoon
    case evening
    case night

    static func from(hour: Int) -> Value {
      if hour < 5 || 21 <= hour {
        return .night
      } else if hour < 12 {
        return .morning
      } else if hour < 17 {
        return .afternoon
      } else {
        return .evening
      }
    }

    static var header: [String] {
      return [
        Value.morning.description,
        Value.afternoon.description,
        Value.evening.description,
        Value.night.description
      ]
    }

    public var description: String {
      switch self {
      case .morning:
        return "morning"
      case .afternoon:
        return "afternoon"
      case .evening:
        return "evening"
      case .night:
        return "night"
      }
    }

    var value: Int { return self.rawValue }
  }

  typealias T = Value

  let state: Variable<(Value, Feature)?> = Variable(nil)
  var tickId: String?

  let name = "partOfDay"
  let header = Value.header

  func produce(input: FeatureProducerInput) -> (Value, Feature)? {
    guard
      let calendar = NSCalendar(calendarIdentifier: NSCalendar.Identifier.gregorian),
      let hour = calendar.components([.hour], from: input.date).hour
      else { return nil }

    let state: Value = Value.from(hour: hour)
    let vector: [Double] = state.encode()

    return (
      state,
      toFeature(vector, date: input.date, tickId: input.tickId)
    )
  }

}
