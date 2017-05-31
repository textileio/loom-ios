//import Foundation
//import RxSwift
//
//internal class HomeFF1BinNetReducer: SetNetReducer {
//  typealias T = String
//  let name = "home_place"
//
//  lazy private(set) var log: Observable<SetPrediction<String>> = self.latestLog
//      .asObservable()
//      .filter { $0 != nil }
//      .map { $0! }
//      .share()
//
//  let latestLog: Variable<SetPrediction<String>?> = Variable(nil)
//
//  func reduce(nextState state: [String: SetFeature?]) {
//    guard
//        let transitionStateIdFeature = state["transition_state_id"],
//        let transitionStateId = transitionStateIdFeature?.header.first,
//        let homeFF1Bin = state["home_ff_1bin"],
//        let isHome = homeFF1Bin?.values.first,
//        isHome == 1
//        else { return }
//
//    latestLog.value = SetPrediction(name: name, created: Date(), value: transitionStateId, version: 1)
//  }
//
//  func validate(prediction: SetPrediction<String>) {
//    latestLog.value = prediction
//  }
//
//}
