//
//  depart.swift
//  Set
//
//  Created by Andrew Hill on 2/1/17.
//  Copyright © 2017 Set. All rights reserved.
//

import Foundation


public extension SetSDK {
  internal func predictStateEnd(leftId: String, date: Date, duration: Double) -> (end: Date, duration: Double, confidence: Double) {
    let calendar = Calendar.current
    // Get the Single CHeckOut Histogram for the leftId
    let checkout = checkOutSketch.find(byId: leftId)
    // Get a tuble of (id, count) for all transitions from leftId
    let transitionsIdCount = transitionsSketch.queryFrom(leftId: leftId).map{ ($0.id, $0.count) }
    // This is the total records that should be in all Durations histograms of this leftId
    let durationsTotal = transitionsIdCount.map{ $0.1 }.reduce(0, +)
    // We will step for this many seconds each loop
    let increment = 60.0 * 5
    // This section just makes the api always give back whole 5 minute dates
    // i needed to do this, or the minor variations between a prediction now and another one 10 seconds from now, may make the predicted exit data move around a bit
    // find nearest whole minute
    let round2sixty = 60 - calendar.component(.second, from: date) % 60
    // the respone for Final timestamp we predict at this place, round up to nearest minute
    var finalDate = calendar.date(byAdding: .second, value: round2sixty, to: date)!
    // find nearest 5 minute
    let round2five = 5 - calendar.component(.minute, from: finalDate) % 5
    // round up our starting date
    finalDate = calendar.date(byAdding: .minute, value: round2five, to: finalDate)!
    // the response for Total Duration we predict at this palce
    var totalDuration = duration + Double(round2five) * 60 + Double(round2sixty)
    
    var cdf = 0.0
    var maxCheckOutCDF = 0.0
    var maxDurationCDF = 0.0
    // Walk forward in time until we find a threshold CDF of Checkout.CDF * Duration.CDF
    while cdf <= 0.1 && totalDuration < 60*60*18 {
      totalDuration += increment
      finalDate = calendar.date(byAdding: .second, value: Int(increment), to: finalDate)!
      
      let checkoutX = checkOutSketch.convertToX(date)
      if let c = checkout {
        var ccdf = 0.0
        if checkoutX < c.domainMin {
          ccdf = 0.0
        } else if checkoutX > c.domainMax {
          ccdf = 1.0
        } else {
          ccdf = c.cdf(checkoutX)
        }
        
        maxCheckOutCDF = max(ccdf, maxCheckOutCDF)
      }
      
      var cdfs = [Double]()
      for idCount in transitionsIdCount {
        if let d = durationsSketch.find(byId: idCount.0) {
          // Here we CDF x Record Count so that histograms are weighted
          var dcdf = 0.0
          if d.count == 0 {
            dcdf = 0.0
          } else if totalDuration < d.domainMin {
            dcdf = 0.0
          } else if d.domainMax < totalDuration {
            dcdf = 1.0
          } else {
            dcdf = d.cdf(totalDuration) * Double(idCount.1)
          }
          cdfs.append( dcdf )
        }
      }
      let avgCdf = cdfs.reduce(0, +) / Double(durationsTotal)
      
      maxDurationCDF = max(avgCdf, maxDurationCDF)
      
      cdf = maxCheckOutCDF * maxDurationCDF
      //increment = increment * 1.05
    }
    
    return (end: finalDate, duration: totalDuration, confidence: cdf)
  }
  
  
  /// Possible future implementation of the public API
  /*
  public func getLeaving(date: Date = Date()) -> (end: Date, duration: Double, confidence: Double)?  {
    if let lastKnownState = checkOutIn.lastKnownState, let id = lastKnownState.id {

      if let _ = checkOutSketch.find(byId: id) {
        let duration = date.timeIntervalSince1970 - lastKnownState.start.timeIntervalSince1970
        return predictStateEnd(leftId: id, date: date, duration: duration)
      }
    }
    return nil
  }
  */
}
