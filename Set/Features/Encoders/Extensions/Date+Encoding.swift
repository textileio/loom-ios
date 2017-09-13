import Foundation

extension Date {

  enum EncodingComponent {
    case month
    case weekday
    case hour
    case ampm
    case minute
  }

  static var header: [String] {
    return [
      "jan", "feb", "mar", "apr", "may", "jun", "jul", "aug", "sep", "oct", "nov", "dec",
      "sun", "mon", "tue", "wed", "thu", "fri", "sat",
      "00", "01", "02", "03", "04", "05", "06", "07", "08", "09", "10", "11",
      "ampm",
      "00", "01", "02", "03", "04", "05"
    ]
  }

  func encode(_ component: EncodingComponent, calendar: Calendar) -> [Int] {
    var value: Int
    var labelCount: Int
    switch component {
    case .month:
      value = calendar.component(.month, from: self) - 1
      labelCount = 12

    case .weekday:
      value = calendar.component(.weekday, from: self) - 1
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
      value = calendar.component(.minute, from: self)
      value = OneHotEncoder.encode(value: Double(value), breaks: Array(stride(from: 10.0, to: 60.0, by: 10.0)))
      labelCount = 6

    }
    return OneHotEncoder.encode(labels: [value], count: labelCount)
  }

  func encode(calendar: Calendar = Calendar.current) -> [Int] {
    let month: [Int] = encode(.month, calendar: calendar)
    let weekday: [Int] = encode(.weekday, calendar: calendar)
    let hour: [Int] = encode(.hour, calendar: calendar)
    let ampm: [Int] = encode(.ampm, calendar: calendar)
    let minute: [Int] = encode(.minute, calendar: calendar)
    return month + weekday + hour + ampm + minute
  }

}
