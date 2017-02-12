import Foundation

public extension SetSDK {

  public func getDeparture(fromKnownState state: SetTransitionState, withWindow window: TimeInterval) -> SetTimePrediction? {
    guard let id = state.id else {
      return nil
    }
    return getDeparture(fromKnownStateId: id, withStart: state.start, withEnd: state.end, withWindow: window)
  }

  internal func getDeparture(fromKnownStateId stateId: String, withStart start: Date, withEnd end: Date, withWindow window: TimeInterval = 300.0) -> SetTimePrediction {
    let calendar = Calendar.current

    // Get the CheckOut Histogram for the state
    let checkout = checkOutSketch.find(byAssociation: stateId)

    // Get a tuple of (id, count) for all transitions from the state
    let transitionsIdCount = transitionsSketch.queryFrom(leftId: stateId).map{ ($0.id, $0.count) }

    // This is the total records that should be in all Durations histograms for the state
    let durationRecordTotal = transitionsIdCount.map{ $0.1 }.reduce(0, +)

    // We will step for this many seconds each loop
    let increment = 60.0 * 5

    // This section just makes the api always give back whole 5 minute dates
    // I needed to do this, or the minor variations between a prediction now and another one 10 seconds from now, may make the predicted exit data move around a bit
    // find nearest whole minute
    let round2sixty = 60 - calendar.component(.second, from: end) % 60

    // Final timestamp we predict at this place, round up to nearest minute
    var finalDate = calendar.date(byAdding: .second, value: round2sixty, to: end)!

    // Find nearest 5 minute
    let round2five = 5 - calendar.component(.minute, from: finalDate) % 5

    // Round up our starting date
    finalDate = calendar.date(byAdding: .minute, value: round2five, to: finalDate)!

    // Total Duration we predict at this palce
    let stateDuration = end.timeIntervalSince1970 - start.timeIntervalSince1970
    var totalDuration = stateDuration + Double(round2five) * 60 + Double(round2sixty)

    var maxWhenNotFound: (Double, Date) = (0.0, finalDate)
    var cdf = 0.0
    var maxCheckOutCDF = 0.0
    var maxDurationCDF = 0.0
    let maxForwardWindow = 60*60*15.0 // how far forward to look for an optimal checkout, 15 hours
    // Walk forward in time until we find a threshold CDF of Checkout.CDF * Duration.CDF
    while cdf <= 0.25 && totalDuration < maxForwardWindow {
      totalDuration += increment
      finalDate = calendar.date(byAdding: .second, value: Int(increment), to: finalDate)!

      let checkoutX = checkOutSketch.valueOf(finalDate)
      if let c = checkout {
        var ccdf = 0.0
        if checkoutX < c.domainMin {
          ccdf = 0.0
        } else if checkoutX > c.domainMax {
          // some confidence they will leave, but we've never seen this before
          // intentionally equal to the while cdf<= statement above, to skip more scanning
          ccdf = 0.11
        } else {
          ccdf = c.cdf(checkoutX)
        }
        
        maxCheckOutCDF = max(ccdf, maxCheckOutCDF)
      }

      var cdfs = [Double]()
      for idCount in transitionsIdCount {
        if let d = durationsSketch.find(byAssociation: idCount.0) {
          // Here we CDF x Record Count so that histograms are weighted
          var dcdf = 0.0
          if d.count == 0 {
            dcdf = 0.0
          } else if totalDuration < d.domainMin {
            dcdf = 0.0
          } else if d.domainMax < totalDuration {
            dcdf = 0.11
          } else {
            dcdf = d.cdf(totalDuration) * Double(idCount.1)
          }
          cdfs.append(dcdf)
        }
      }
      if durationRecordTotal == 0 {
        cdf = 0 // TODO: No transitions from this place. So, write other means to get likely duration here.
      } else {
        let avgCdf = cdfs.reduce(0, +) / Double(durationRecordTotal)
        maxDurationCDF = max(avgCdf, maxDurationCDF)
        cdf = maxCheckOutCDF * maxDurationCDF
      }
      
      if cdf > maxWhenNotFound.0 {
        maxWhenNotFound = (cdf, finalDate)
      }
    }
    // in case we scanned the whole window, don't just give back the last value, give back the best found
    if totalDuration >= maxForwardWindow {
      cdf = maxWhenNotFound.0
      finalDate = maxWhenNotFound.1
      if cdf <= 0.121 {
        cdf = 0.0
      }
    }
    return SetTimePrediction(finalDate, window: window, confidence: cdf)
  }

}
