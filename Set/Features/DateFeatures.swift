import Foundation

extension Date {

  struct MonthFeature {

    let month: Int
    let encoder: FeatureEncoder = FeatureEncoder(labelCount: 12)

    init(_ date: Date, calendar: Calendar) {
      self.month = calendar.component(.month, from: date) - 1
    }

    func toVector() -> [Float] {
      return encoder.encode([month])
    }
    
  }

  struct WeekdayFeature {

    let weekday: Int
    let encoder: FeatureEncoder = FeatureEncoder(labelCount: 7)

    init(_ date: Date, calendar: Calendar) {
      self.weekday = calendar.component(.month, from: date) - 1
    }

    func toVector() -> [Float] {
      return encoder.encode([weekday])
    }
    
  }

  struct HourFeature {

    let hour: Int
    let encoder: FeatureEncoder = FeatureEncoder(labelCount: 12)

    init(_ date: Date, calendar: Calendar) {
      var hour = calendar.component(.hour, from: date)
      if hour > 11 {
        hour -= 12
      }
      self.hour = hour
    }

    func toVector() -> [Float] {
      return encoder.encode([hour])
    }
    
  }

  struct AMPMFeature {

    let ampm: Float

    init(_ date: Date, calendar: Calendar) {
      self.ampm = calendar.component(.hour, from: date) > 11 ? 1.0: 0.0
    }

    func toVector() -> [Float] {
      return [ampm]
    }
    
  }

  struct MinuteFeature {

    let minute: Double
    let encoder: FeatureEncoder = FeatureEncoder(labelCount: 6)

    let binEncoder: BinEncoder = BinEncoder(breaks: Array(stride(from: 10.0, to: 60.0, by: 10.0)))

    init(_ date: Date, calendar: Calendar) {
      self.minute = Double(calendar.component(.minute, from: date))
    }

    func toVector() -> [Float] {
      return encoder.encode([binEncoder.encode(minute)])
    }
    
  }

  struct DateFeature {

    let date: Date
    let calendar: Calendar

    init(_ date: Date, calendar: Calendar) {
      self.date = date
      self.calendar = calendar
    }

    func toVector() -> [Float] {
      return MonthFeature(date, calendar: calendar).toVector() +
        WeekdayFeature(date, calendar: calendar).toVector() +
        HourFeature(date, calendar: calendar).toVector() +
        AMPMFeature(date, calendar: calendar).toVector() +
        MinuteFeature(date, calendar: calendar).toVector()
    }
  }

}
