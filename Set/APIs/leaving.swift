//
//  depart.swift
//  Set
//
//  Created by Andrew Hill on 2/1/17.
//  Copyright © 2017 Set. All rights reserved.
//

import Foundation


public extension SetSDK {
  private func predictDeparture(leftId: String, date: Date, duration: Double) -> (leaving: Date, duration: Double, confidence: Double) {
    let calendar = Calendar.current
    // Get the Single CHeckOut Histogram for the leftId
    let checkout = checkOutSketch.find(byId: leftId)
    // Get a tuble of (id, count) for all transitions from leftId
    let transitionsIdCount = transitionsSketch.queryFrom(leftId: leftId).map{ ($0.id, $0.count) }
    // This is the total records that should be in all Durations histograms of this leftId
    let durationsTotal = transitionsIdCount.map{ $0.1 }.reduce(0, +)
    // We will step for this many seconds each loop
    var increment = 60.0 * 5
    // the response for Total Duration we predict at this palce
    var totalDuration = duration
    // the respone for Final timestamp we predict at this place
    var finalDate = date
    
    var cdf = 0.0
    var maxCheckOutCDF = 0.0
    var maxDurationCDF = 0.0
    // Walk forward in time until we find a threshold CDF of Checkout.CDF * Duration.CDF
    while cdf <= 0.75 && totalDuration < 60*60*24 {
      totalDuration += increment
      finalDate = calendar.date(byAdding: .second, value: Int(increment), to: finalDate)!
      
      let checkoutX = checkOutSketch.convertToX(date)
      if let c = checkout {
        var ccdf = 0.0
        if checkoutX < c.domainMin {
          ccdf = 0.5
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
            dcdf = 0.5
          } else if totalDuration < d.domainMin {
            dcdf = 0.5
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
      increment = increment * 1.05
    }
    
    return (leaving: finalDate, duration: totalDuration, confidence: cdf)
  }
  
  
  public func getLeaving(date: Date = Date()) -> (leaving: Date, duration: Double, confidence: Double)?  {
    if let lastKnownState = checkOutIn.lastKnownState, let id = lastKnownState.id {
      //print(checkOutSketch.histograms.count)
      //print()
      if let _ = checkOutSketch.find(byId: id) {
        print("okay", date)
        let duration = date.timeIntervalSince1970 - lastKnownState.start.timeIntervalSince1970
        /print("left", id)
        return predictDeparture(leftId: id, date: date, duration: duration)
      }
    }
    return nil
  }
}
