import Foundation
import RxSwift

internal final class DwellTimePredictionStream: PredictionStream {
  typealias T = Double
  internal let name = "dwell_duration"
  internal var groupId = UUID().uuidString

  lazy private(set) var stream: Observable<SetPrediction<Double>> = self.latest
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
    .share()

  internal let latest: Variable<SetPrediction<Double>?> = Variable(nil)

  init() {
    SetSDK.instance.featureState.onNext { state in
      self.reduce(nextState: state)
    }
  }

  func validate(value: Double, association: String) -> SetPrediction<Double> {
    let groupId = self.groupId
    self.groupId = UUID().uuidString
    return SetPrediction(name: name, value: value, association: association, groupId: groupId, created: Date(), validation: true)
  }

  func reduce(nextState state: [String: SetFeature?]) {
    guard
      let transitionStateIdFeature = state["transition_state_id"],
      let transitionStateId = transitionStateIdFeature?.header[0],
      let durationFF4Bin = state["duration_ff_4bin"],
      let predictedDuration = durationFF4Bin?.values[1]
      else { return }

    latest.value = SetPrediction(name: name, value: predictedDuration, association: transitionStateId, groupId: groupId, created: Date(), validation: false)
  }

}
