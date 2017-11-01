import Foundation

extension Date {

  struct Formatter {
    static let iso8601: DateFormatter = {
      let formatter = DateFormatter()
      formatter.calendar = Calendar(identifier: .iso8601)
      formatter.locale = Locale(identifier: "en_US_POSIX")
      formatter.timeZone = TimeZone(secondsFromGMT: 0)
      formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSX"
      return formatter
    }()
  }

  var iso8601: String {
    return Formatter.iso8601.string(from: self)
  }

  struct LocalFormatter {
    static let iso8601: DateFormatter = {
      let formatter = DateFormatter()
      formatter.calendar = Calendar(identifier: .iso8601)
      formatter.locale = Locale(identifier: "en_US_POSIX")
      formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSX"
      return formatter
    }()
  }

  var iso8601Local: String {
    return LocalFormatter.iso8601.string(from: self)
  }

  var milliseconds: Int {
    return Int(self.timeIntervalSince1970 * 1000.0)
  }

  init(millisecondsSince1970: Int) {
    self.init(millisecondsSince1970: Double(millisecondsSince1970))
  }

  init(millisecondsSince1970: Double) {
    self.init(timeIntervalSince1970: millisecondsSince1970 / 1000)
  }
  
}
