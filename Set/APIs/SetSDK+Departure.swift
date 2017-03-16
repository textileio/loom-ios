import Foundation
import Sketches

public extension SetSDK {


  public func getDeparture(fromKnownState state: SetTransitionState, withWindow window: TimeInterval) -> SetTimePrediction? {
    guard let id = state.id else {
      return nil
    }
    return getDeparture(fromKnownStateId: id, withEnd: state.end, withDuration: state.end.timeIntervalSince(state.start))
  }

  /* Motified to use the nextFromMarkov to first find the next transition we'd suspect 
     and then using that transition, find the time that would mean we would leave.
     Helps to consolidate the # of predictive functions we are trying to create.
   */
  internal func getDeparture(fromKnownStateId stateId: String, withEnd end: Date, withDuration duration: TimeInterval) -> SetTimePrediction {
    let prediction = nextFromMarkov(leftId: stateId, duration: duration, time: end)
    if let prediction = prediction, prediction.count > 0 {
      let leftEnd = prediction[0].leftEnd
      let maxWindow = prediction.map { abs($0.leftEnd.timeIntervalSince(leftEnd)) }.sorted(by: { $0 > $1})
      let window = maxWindow[0] * 0.95
      return SetTimePrediction(
        leftEnd,
        window: window,
        confidence: prediction[0].probability
      )
    } else {
      return getDepartureFromUnknown(fromKnownStateId: stateId, withEnd: end)
    }
  }
  // In the case that we don't know where we are, we can run a prediciton of departureFromUnknown
  internal func getDepartureFromUnknown(fromKnownStateId stateId: String, withEnd end: Date, withWindow window: TimeInterval = 300.0) -> SetTimePrediction {
    let calendar = Calendar.current
    // This section just makes the api always give back whole 5 minute dates
    // I needed to do this, or the minor variations between a prediction now
    // and another one 10 seconds from now, may make the predicted exit data
    // move around a bit (find nearest whole 15 minutes)
    var finalDate = roundTimeUpToWhole(end, minutes: 15)
    // How far forward to look for an optimal checkout, 15 hours
    let maxForwardWindow = 60*60*5.0
    // Get the CheckOut Histogram for the state
    let checkout = checkOutSketch.find(byAssociation: stateId)
    let checkoutX = checkOutSketch.valueOf(finalDate)
    var confidence = 0.0
    // cases where we have seen checkouts from this place before
    if let checkout = checkout {
      if checkoutX < checkout.domainMin && checkout.domainMin - checkoutX < maxForwardWindow {
        // The minCheckout we've seen before is less then our scan, take it!
        let bestCheckout = checkout.bins.first?.center
        // Use probWindow because we want PDF over window with 'edge' wrapping
        confidence = checkout.probWindow(bestCheckout!.nextUp, withWindow: 60.0 * 15)
        finalDate = calendar.date(byAdding: .second, value: Int(bestCheckout! - checkoutX), to: finalDate)!
      } else if checkoutX > checkout.domainMax {
        // We've never stayed this late before, so let's check our Duration data for our best guess
        if let place = placesSketch.find(byId: stateId) {
          var neighborhood = placesSketch.getKNN(10, toPoint: place.median, maxDistanceInMeters: 50000).flatMap{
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
        var bestCheckout = checkoutX
        var movingConfidence = confidence.nextUp
        // We will step for this many seconds each loop
        let increment = 60.0 * 15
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
    // round up to 15
    finalDate = roundTimeUpToWhole(finalDate, minutes: 15)
    return SetTimePrediction(finalDate, window: window, confidence: confidence)
  }
}
