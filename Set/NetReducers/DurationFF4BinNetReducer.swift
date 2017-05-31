//import Foundation
//import RxSwift
//
//internal class DurationFF4BinNetReducer: SetNetReducer {
//  typealias T = Double
//  let name = "dwell_time"
//
//  lazy private(set) var log: Observable<SetPrediction<Double>> = self.latestLog
//      .asObservable()
//      .filter { $0 != nil }
//      .map { $0! }
//      .share()
//
//  let latestLog: Variable<SetPrediction<Double>?> = Variable(nil)
//
//  func reduce(nextState state: [String: SetFeature?]) {
//    guard
//        let durationFF4Bin = state["duration_ff_4bin"],
//        let predictedDuration = durationFF4Bin?.values[1]
//        else { return }
//
//    latestLog.value = SetPrediction(name: name, created: Date(), value: predictedDuration, version: 1)
//  }
//
//  func validate(prediction: SetPrediction<Double>) {
//    latestLog.value = prediction
//  }
//}
