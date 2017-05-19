import Foundation

extension Date {

  enum EncodingComponent {
    case month
    case weekday
    case hour
    case ampm
    case minute
  }

  func encode(_ component: EncodingComponent, calendar: Calendar) -> [Float] {
    var value: Int
    var labelCount: Int
    switch component {
    case .month:
      value = calendar.component(.month, from: self) - 1
      labelCount = 12

    case .weekday:
      value = calendar.component(.month, from: self) - 1
      labelCount = 7

    case .hour:
      value = calendar.component(.hour, from: self)
      if value > 11 {
        value -= 12
      }
      labelCount = 12

    case .ampm:
      value = calendar.component(.hour, from: self) > 11 ? 0: 1
      labelCount = 1

    case .minute:
      let binEncoder = BinEncoder(breaks: Array(stride(from: 10.0, to: 60.0, by: 10.0)))
      value = calendar.component(.minute, from: self)
      value = binEncoder.encode(Double(value))
      labelCount = 6

    }
    return OneHotEncoder(labelCount: labelCount).encode([value])
  }

  func encode(calendar: Calendar = Calendar.current) -> [Float] {
    return encode(.month, calendar: calendar)
      + encode(.weekday, calendar: calendar)
      + encode(.hour, calendar: calendar)
      + encode(.ampm, calendar: calendar)
      + encode(.minute, calendar: calendar)
  }

}
