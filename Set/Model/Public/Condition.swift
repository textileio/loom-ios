public enum Condition {
  case any
  case anyTime
  case normalTime
  case earlierThanNormal
  case laterThanNormal
  case anyDuration
  case normalDuration
  case longerThanNormal
  case anyFrequency
  case lowFrequency
  case mediumFrequency
  case highFrequency
  case lessThan(count: Int, inPastInterval: TimeInterval)
  case lessThanOrEqualTo(count: Int, inPastInterval: TimeInterval)
  case equalTo(count: Int, inPastInterval: TimeInterval)
  case greaterThanOrEqualTo(count: Int, inPastInterval: TimeInterval)
  case greaterThan(count: Int, inPastInterval: TimeInterval)
}
