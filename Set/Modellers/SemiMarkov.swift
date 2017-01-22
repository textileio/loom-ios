import Foundation
import Sketches

class Markov {
  private var transitions: Transitions
  private var durations: Set<Histogram>
  
  init(transitions: Transitions, durations: Set<Histogram>) {
    self.transitions = transitions
    self.durations = durations
  }

  /**
   Return probability of a single transition for given duration.
   
   - Parameters:
   - leftId: ID of the start State.
   - duration: the measured duration at leftId
   - extendableDuration: Bool, says that duration may be longer than now, increase it if needed
   
   
   - Returns: A tuple of best match (probability, rightId, duration)
   
   */
  public func next( leftId: String, duration: Double, extendableDuration: Bool = true) -> (Double, String, Double) {
    if extendableDuration {
      var maxProb = DBL_MIN
      var rightId = ""
      for transition in transitions.queryFrom(leftId: leftId) {
        var prob = Double(transition.count) / Double(transitions.visitationFrom(leftId: leftId))
        for histogram in durations.filter({ $0.id == transition.id }) {
          prob *= histogram.pdf(duration)
        }
        if prob > maxProb {
          maxProb = prob
          rightId = transition.rightId
        }
      }
      return (maxProb, rightId, duration)
    } else {
      var maxProb = DBL_MIN
      var durationProb = DBL_MIN
      var rightId = ""
      for transition in transitions.queryFrom(leftId: leftId) {
        var targetDuration = duration
        var countMax = -1
        var prob = Double(transition.count) / Double(transitions.visitationFrom(leftId: leftId))
        for histogram in durations.filter({ $0.id == transition.id }) {
          // walk up the Bin.count hill, look for the peak, choose that as duration, exit
          for bin in histogram.bins.filter({ $0.center > duration }) {
            if bin.count > countMax {
              countMax = bin.count
              targetDuration = bin.center
              break
            }
          }
          prob *= histogram.pdf(targetDuration)
        }
        if prob > maxProb {
          durationProb = targetDuration
          maxProb = prob
          rightId = transition.rightId
        }
      }
      return (maxProb, rightId, durationProb)
    }
  }
  
  /**
   Return all possible probabilities from a given state for given duration.
   
   - Parameters:
   - leftId: ID of the start State.
   - duration: the measured duration at leftId
   
   - Returns: A tuple of best match (rightId, probability)
   
   */
  public func allNext( leftId: String, duration: Double) -> Array<(String, Double)> {
    var results = [(String, Double)]()
    for transition in transitions.queryFrom(leftId: leftId) {
      var prob = Double(transition.count) / Double(transitions.visitationFrom(leftId: leftId))
      for histogram in durations.filter({ $0.id == transition.id }) {
        prob *= histogram.pdf(duration)
      }
      results.append((transition.rightId, prob))
    }
    return results
  }

  /**
   Return probability of a single transition for given duration.
   
   - Parameters:
   - leftId: ID of the start State.
   - duration: the measured duration at leftId
   - rightId: ID of the end State.
   
   - Returns: A Double probability
   
   */
  public func query( leftId: String, duration: Double, rightId: String) -> Double {
    var prob = 0.0
    if let transition = transitions.getTransition(leftId: leftId, rightId: rightId) {
      prob = Double(transition.count) / Double(transitions.visitationFrom(leftId: leftId))
      for histogram in durations.filter({ $0.id == transition.id }) {
        prob *= histogram.pdf(duration)
      }
    }
    return max(prob, 1e-6)
  }

  /**
   Return query result of path.
   
   - Parameters:
   - paths: An Array of state transition tuples (leftId, duration, rightId).
   
   - Returns: An Array of tuples with state transitions and corresponding
   probabilities. The tuple also includes the joint probability of the query
   'chain': (start, duration, end, probability, joint probability)
   
   */
  public func query( paths: Array<(String, Double, String)>) -> Array<(String, Double, String, Double, Double)> {
    var probs = [Double]()
    for path in paths {
      let prob = query( leftId: path.0, duration: path.1, rightId: path.2 )
      probs.append(prob)
    }
    let jointProbability = probs.reduce(1.0, {$0 * $1})
    var results = Array<(String, Double, String, Double, Double)>()
    for ((s1, d, s2), prob) in zip(paths, probs) {
      results.append((s1, d, s2, prob, jointProbability))
    }
    return results
  }
  
  /**
   Transition probability from leftId to rightId
   
   - Parameters:
   - leftId: ID of start State.
   - rightId: ID of end State.
   */
  public func transitionProbability(leftId: String, rightId: String) -> Double {
    var prob = 0.0
    if let transition = transitions.getTransition(leftId: leftId, rightId: rightId) {
      prob = Double(transition.count) / Double(transitions.visitationFrom(leftId: leftId))
    }
    return max(prob, 1e-6)
  }
  
  /**
   Probability of waiting at leftId for duration d before transition to rightId.
   
   - Parameters:
   - leftId: ID of the start State.
   - rightId: ID of the end State.
   - d: The total duration at state i.
   */
  private func durationDensity( leftId: String, rightId: String, duration: Double ) -> Double {
    var prob = 0.0
    if let transition = transitions.getTransition(leftId: leftId, rightId: rightId) {
      for histogram in durations.filter({ $0.id == transition.id }) {
        prob = histogram.pdf(duration)
      }
    }
    return max(prob, 1e-6)
  }
}

