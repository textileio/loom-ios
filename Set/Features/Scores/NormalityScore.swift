import Foundation

// A structure to store and encode any generic normality score, where a normality score is defined as:
//   "A density value signed by directional distance to largest bin in a histogram".
internal struct NormalityScore {

  enum Value: EncodableEnum {
    case early
    case normal
    case late

    static var header: [String] {
      return ["early", "normal", "late"]
    }

    var value: Int {
      switch self {
      case .early:
        return 0
      case .normal:
        return 1
      case .late:
        return 2
      }
    }
  }

  static var header: [String] {
    return Value.header + ["score"]
  }

  var score: Double

  var state: Value {
    if score > 0.5 {
      return .late
    } else if score < -0.5 {
      return .early
    }
    return .normal
  }

  init(maxBinMean: Double, mean: Double, density: Double) {
    // TODO: Implement logic here
    score = 0.0
  }
}
