import Foundation
import RxSwift

internal protocol SetNetReducer {
  associatedtype T
  var name: String { get }

  var log: Observable<SetPrediction<T>> { get }
  var latestLog: Variable<SetPrediction<T>?> { get }

  func reduce(nextState state: [String: SetFeature?])
  func validate(prediction: SetPrediction<T>)
}
