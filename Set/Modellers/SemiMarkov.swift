//import Foundation
//import Sketches
//
//struct Markov {
//  private var places: Places
//  private var transitions: Transitions
//  private var durations: Durations
//  
//  init(places: Places, transitions: Transitions, durations: Durations) {
//    self.places = places
//    self.transitions = transitions
//    self.durations = durations
//  }
//
//  /**
//   Return probability of a single transition for given duration.
//   
//   - Parameters:
//   - leftId: ID of the start State.
//   - duration: the measured duration at leftId
//   - extendableDuration: Bool, says that duration may be longer than now, increase it if needed
//   
//   - Returns: A tuple of best match (probability, rightId, duration)
//   */
//  func next(leftId: String, duration: TimeInterval, extendableDuration: Bool = true) -> MarkovPrediction? {
//    /// get all transitions that start at leftId
//    let allTransitions = transitions.queryFrom(leftId: leftId)
//
//    // if we don't have any transitions, we can't do anything here
//    guard allTransitions.count > 0 else {
//      return nil
//    }
//
//    /// the rightId of the highest probability
//    var rightId = ""
//    /// the sum of probabilities from all possible scenarios
//    var totalProb = 0.0
//    /// the duration of the most probable transition
//    var transitionDuration = 0.0
//    /// a simple count of all transitions that have been seen starting at leftId
//    /// if this value was Zero, that's where we can try to get a guess outside of Markov
//    let allTransitionsCount = Double(allTransitions.count)
//
//    /// look for the single exact best next prediction if you checkout of leftId after duration (no longer)
//    if !extendableDuration {
//      /// the highest observed probability
//      var maxProb = DBL_MIN
//      /// get all transitions that start at leftId
//      for transition in allTransitions {
//        /// calculate the probability of this transition compared to all transitions
//        var prob = Double(transition.count) / allTransitionsCount
//        /// Grab the corresponding Histogram from the durations
//        if let histogram = durations.histograms.filter({ $0.association == transition.id }).first {
//          var cdf = 0.0
//          if duration < histogram.domainMin {
//            cdf = 0.0
//          } else if duration > histogram.domainMax {
//            cdf = 1.0
//          } else {
//            cdf = histogram.cdf(duration)
//          }
//          prob *= cdf
//        }
//        /// update the total observed probabilities
//        totalProb += prob
//        /// if this is our best probability yet, save it
//        if prob > maxProb {
//          maxProb = prob
//          rightId = transition.rightId
//          transitionDuration = transition.between
//        }
//      }
//      /// Reduce +inf records to just be 100%
//      // maxProb = min(maxProb / totalProb, 1.0)
//      /// Return our next object
//      return MarkovPrediction(leftId: leftId,
//                              rightId: rightId,
//                              duration: duration,
//                              transitionDuration: transitionDuration,
//                              probability: maxProb,
//                              normalization: totalProb)
//    } else {
//      /// best probability seen exactly at given duration
//      var maxNowProb = DBL_MIN
//      /// best probability if walk up histogram (only if duration probability increasing)
//      var maxPeakProb = DBL_MIN
//      /// the final duration where probability starts decreasing again
//      var peakDuration = 0.0
//      /// the destination if you wait until the peak duration
//      var peakRightId = ""
//      /// get all transitions that start at leftId
//      for transition in allTransitions {
//        /// just the probability of seeing this transition at all
//        let prob = Double(transition.count) / allTransitionsCount
//        /// store that prob as the starting probability for the given duration
//        var nowProb = prob * 1.0
//        /// store the prob as the starting probability for the walk up the histogram
//        var peakProb = prob * 1.0
//        /// store the current duration as the first best guess for peak duration
//        var peakDur = duration
//        /// get the Histogram that corresponds to this transition
//        if let histogram = durations.histograms.filter({ $0.association == transition.id }).first {
//          /// update the nowProb by multiplying with the probability it happening at the current duration
//          var cdf = 0.0
//          if duration < histogram.domainMin {
//            cdf = 0.0
//          } else if duration > histogram.domainMax {
//            cdf = 1.0
//          } else {
//            cdf = histogram.cdf(duration)
//          }
//          nowProb *= cdf
//          /// we'll use countMax to see if by moving right, we will find greater probability of the transition (walk up hill)
//          var countMax = -1
//          /// iterate over each bin in the histogram to the right of the current duration's bin
//          innerloop: for bin in histogram.bins.filter({ $0.center > duration }).sorted(by: { (a, b) -> Bool in
//            a.center < b.center
//          }) {
//            /// if the count of the bin is greater than our count max, record its center as the best guess for departure time.
//            if bin.count > countMax {
//              countMax = bin.count
//              peakDur = bin.center
//            } else if bin.count < countMax {
//              /// if we start going downhill, break out of the loop
//              break innerloop
//            }
//          }
//          /// update the peakProb with the pdf of the center of the best bin
//          var peakCdf = 0.0
//          if duration < histogram.domainMin {
//            peakCdf = 0.0
//          } else if duration > histogram.domainMax {
//            peakCdf = 1.0
//          } else {
//            peakCdf = histogram.cdf(peakDur)
//          }
//          peakProb *= peakCdf
//
//        }
//        /// update our total bin for normalizing all probabilities
//        totalProb += max(nowProb, peakProb)
//        /// record our best move for the current duration
//        if nowProb > maxNowProb {
//          maxNowProb = nowProb
//          rightId = transition.rightId
//          transitionDuration = transition.between
//        }
//        /// record our best move if allowed to dwell
//        if peakProb > maxPeakProb {
//          maxPeakProb = peakProb
//          peakDuration = peakDur
//          peakRightId = transition.rightId
//        }
//      }
//      /// send off our response
//      return MarkovPrediction(leftId: leftId,
//                              rightId: rightId,
//                              duration: duration,
//                              transitionDuration: transitionDuration,
//                              probability: min(maxNowProb, 1.0),
//                              normalization: totalProb,
//                              peakRightId: peakRightId,
//                              peakDuration: peakDuration,
//                              peakProbability: min(maxPeakProb, 1.0))
//    }
//  }
//  
//  /**
//   Return all possible probabilities from a given state for given duration.
//   
//   - Parameters:
//   - leftId: ID of the start State.
//   - duration: the measured duration at leftId
//   
//   - Returns: An array of MarkovNexts
//   */
//  func allNext(leftId: String, duration: TimeInterval) -> [MarkovPrediction]? {
//
//    let allTransitions = transitions.queryFrom(leftId: leftId)
//    // if we don't have any transitions, we can't do anything here
//    guard allTransitions.count > 0 else {
//      return nil
//    }
//
//    var results = [MarkovPrediction]()
//    var tmpResults = [(String, TimeInterval, Double)]()
//    var totalProb = 0.0
//    let allTransitionsCount = Double(allTransitions.count)
//
//    for transition in allTransitions {
//      var prob = Double(transition.count) / allTransitionsCount
//      if let histogram = durations.histograms.filter({ $0.association == transition.id }).first {
//        var cdf = 0.0
//        if duration < histogram.domainMin {
//          cdf = 0.0
//        } else if duration > histogram.domainMax {
//          cdf = 1.0
//        } else {
//          cdf = histogram.cdf(duration)
//        }
//        prob *= cdf
//      }
//      // takes into account how much we know abou this place
//      // we may want to duplicate this step in the single step markov above
//      if let placeMass = places.find(byId: transition.rightId)?.mass {
//        prob *= placeMass / places.places.reduce(0) { $0.0 + $0.1.mass }
//      }
//      totalProb += prob
//      tmpResults.append((transition.rightId, transition.between, prob))
//    }
//    for result in tmpResults {
//      results.append(MarkovPrediction(leftId: leftId,
//                                      rightId: result.0,
//                                      duration: duration,
//                                      transitionDuration: result.1,
//                                      probability: result.2,
//                                      normalization: totalProb == 0 ? 1 : totalProb))
//    }
//
//    return results
//  }
//
//  /**
//   Return probability of a single transition for given duration.
//   
//   - Parameters:
//   - leftId: ID of the start State.
//   - duration: the measured duration at leftId
//   - rightId: ID of the end State.
//   
//   - Returns: A Double probability
//   */
//  func query(leftId: String, duration: TimeInterval, rightId: String) -> Double {
//    var prob = 0.0
//    if let transition = transitions.getTransition(leftId: leftId, rightId: rightId) {
//      prob = Double(transition.count) / Double(transitions.visitationCountFrom(leftId: leftId))
//      if let histogram = durations.histograms.filter({ $0.association == transition.id }).first {
//        var cdf = 0.0
//        if duration < histogram.domainMin {
//          cdf = 0.0
//        } else if duration > histogram.domainMax {
//          cdf = 1.0
//        } else {
//          cdf = histogram.cdf(duration)
//        }
//        prob *= cdf
//      }
//    }
//    return max(prob, 1e-6)
//  }
//
//  /**
//   Return query result of path.
//   
//   - Parameters:
//   - paths: An Array of state transition tuples (leftId, duration, rightId).
//   
//   - Returns: An Array of tuples with state transitions and corresponding
//   probabilities. The tuple also includes the joint probability of the query
//   'chain': (start, duration, end, probability, joint probability)
//   */
//  func query(paths: [(String, Double, String)]) -> [(String, Double, String, Double, Double)] {
//    var probs = [Double]()
//    for path in paths {
//      let prob = query( leftId: path.0, duration: path.1, rightId: path.2 )
//      probs.append(prob)
//    }
//    let jointProbability = probs.reduce(1.0, {$0 * $1})
//    var results = [(String, Double, String, Double, Double)]()
//    for ((s1, d, s2), prob) in zip(paths, probs) {
//      results.append((s1, d, s2, prob, jointProbability))
//    }
//    return results
//  }
//  
//  /**
//   Transition probability from leftId to rightId
//   
//   - Parameters:
//   - leftId: ID of start State.
//   - rightId: ID of end State.
//   */
//  func transitionProbability(leftId: String, rightId: String) -> Double {
//    var prob = 0.0
//    if let transition = transitions.getTransition(leftId: leftId, rightId: rightId) {
//      prob = Double(transition.count) / Double(transitions.visitationCountFrom(leftId: leftId))
//    }
//    return max(prob, 1e-6)
//  }
//  
//  /**
//   Probability of waiting at leftId for duration d before transition to rightId.
//   
//   - Parameters:
//   - leftId: ID of the start State.
//   - rightId: ID of the end State.
//   - d: The total duration at state i.
//   */
//  private func durationDensity(leftId: String, rightId: String, duration: TimeInterval) -> Double {
//    var prob = 0.0
//    if let transition = transitions.getTransition(leftId: leftId, rightId: rightId) {
//      if let histogram = durations.histograms.filter({ $0.association == transition.id }).first {
//        if duration > histogram.domainMax {
//          prob = 1.0
//        } else {
//          prob = histogram.cdf(duration)
//        }
//      }
//    }
//    return max(prob, 1e-6)
//  }
//}
