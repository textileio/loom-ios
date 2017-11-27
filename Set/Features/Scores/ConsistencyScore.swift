import Foundation

// A structure to store and encode any generic consistency score, where a consistency score is defined as:
//   "The mean resultant length/vector of a given polar distribution".
internal struct ConsistencyScore {

  enum Value: EncodableEnum {
    case singular
    case consistent
    case variable

    static var header: [String] {
      return ["singular", "consistent", "variable"]
    }

    var value: Int {
      switch self {
      case .singular:
        return 0
      case .consistent:
        return 1
      case .variable:
        return 2
      }
    }
  }

  static var header: [String] {
    return Value.header + ["score"]
  }

  func encode() -> [Double] {
    var encoded = state.encode()
    encoded.append(score)
    return encoded
  }

  var score: Double

  var state: Value {
    if score > (1 - 1e-6) { // This is arbitrary
      return .singular
    } else if score > 0.8 {
      return .consistent
    }
    return .variable
  }

  init(score: Double) {
    self.score = score
  }
}

