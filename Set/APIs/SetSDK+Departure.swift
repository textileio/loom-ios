import Foundation
import Sketches

public extension SetSDK {


  public func getDeparture(fromKnownState state: SetTransitionState, withWindow window: TimeInterval) -> SetTimePrediction? {
    guard let id = state.id else {
      return nil
    }
    return getDeparture(fromKnownStateId: id, withEnd: state.end, withDuration: state.end.timeIntervalSince(state.start))
  }

  internal func getDeparture(fromKnownStateId stateId: String, withEnd end: Date, withDuration duration: TimeInterval) -> SetTimePrediction {
    let prediction = nextFromMarkov(leftId: stateId, duration: duration, time: end)
    if let prediction = prediction, prediction.count > 0 {
      let leftEnd = prediction[0].leftEnd
      let maxWindow = prediction.map { abs($0.leftEnd.timeIntervalSince(leftEnd)) }.sorted(by: { $0 > $1})
      let window = maxWindow[0] * 0.95
      return SetTimePrediction(
        leftEnd.addingTimeInterval(prediction[0].duration),
        window: window,
        confidence: prediction[0].probability
      )
    } else {
      return getDepartureFromUnknown(fromKnownStateId: stateId, withEnd: end)
    }
  }

  internal func getDepartureFromUnknown(fromKnownStateId stateId: String, withEnd end: Date, withWindow window: TimeInterval = 300.0) -> SetTimePrediction {
    let calendar = Calendar.current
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
    // how far forward to look for an optimal checkout, 15 hours
    let maxForwardWindow = 60*60*5.0
    
    
    // Get the CheckOut Histogram for the state
    let checkout = checkOutSketch.find(byAssociation: stateId)
    let checkoutX = checkOutSketch.valueOf(finalDate)
    var confidence = 0.0
    // cases where we have seen checkouts from this place before
    if let checkout = checkout {
      if checkoutX < checkout.domainMin && checkout.domainMin - checkoutX < maxForwardWindow {
        // The minCheckout we've seen before is less then our scan, take it!
//        print("minCheckout")
        let bestCheckout = checkout.bins.first?.center
        confidence = checkout.pdf(bestCheckout!.nextUp) // use PDF because CDF will be <>0
        finalDate = calendar.date(byAdding: .second, value: Int(bestCheckout! - checkoutX), to: finalDate)!
      } else if checkoutX > checkout.domainMax {
        // We've never stayed this late before, so let's check our Duration data for our best guess
//        print("overFlow")
        if let place = placesSketch.find(byId: stateId) {
          var neighborhood = placesSketch.getKNN(10, toPoint: place.median, limitBy: 50000).flatMap{
              checkInSketch.find(byAssociation: $0.id)?.bins
            }
            .flatMap{
              $0
            }
            .filter{
              $0.center > checkoutX
            }
            .map{
              ($0.center, $0.count)
            }.sorted {
                $0.0 < $1.0
            }
          let total = Double(neighborhood.map{$0.1}.reduce(0){$0+$1})
          var recordCount = 0.0
          var bestCheckout = checkoutX
          while confidence < 0.2 && 0 < neighborhood.count {
            let bin = neighborhood.remove(at: 0)
            bestCheckout = bin.0
            recordCount += Double(bin.1)
            confidence = recordCount / total
           }
           finalDate = calendar.date(byAdding: .second, value: Int(bestCheckout - checkoutX), to: finalDate)!
        }
      } else {
        // we are current in the range of Checkouts we've seen before, so let's scan for the closest optimal checkout
//        print("real")
        var bestCheckout = checkoutX
        var movingConfidence = confidence.nextUp
        // We will step for this many seconds each loop
        let increment = 60.0 * 5
        // confidence - some reasonable down blip
        while movingConfidence > confidence && bestCheckout < checkout.domainMax {
          confidence = movingConfidence
          bestCheckout += increment
          movingConfidence = checkout.pdf(bestCheckout) * checkout.cdf(bestCheckout)
        }
        bestCheckout -= increment
        confidence = checkout.cdf(bestCheckout)
        finalDate = calendar.date(byAdding: .second, value: Int(bestCheckout - checkoutX), to: finalDate)!
      }
    } else {
      /* predict for an unknown? */
    }
    // round up to 5
    let nextDiff = 5 - calendar.component(.minute, from: finalDate) % 5
    finalDate = calendar.date(byAdding: .minute, value: nextDiff, to: finalDate) ?? finalDate
    return SetTimePrediction(finalDate, window: window, confidence: confidence)
  }
}
