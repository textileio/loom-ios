import Foundation

extension String {

  var dateFromISO8601: Date? {
    return Date.Formatter.iso8601.date(from: self)
  }

  var utf8Encoded: Data {
    return self.data(using: .utf8)!
  }
  
}
