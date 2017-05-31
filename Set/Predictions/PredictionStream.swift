import Foundation
import RxSwift

internal protocol PredictionStream {
  associatedtype T
  var name: String { get }
  var groupId: String { get set }
  var stream: Observable<SetPrediction<T>> { get }
  var latest: Variable<SetPrediction<T>?> { get }

  init()
  func validate(value: T, association: String) -> SetPrediction<T>
  func reduce(nextState state: [String: SetFeature?])
}

extension PredictionStream {
  func validate(value: T, association: String) -> Observable<SetPrediction<T>> {
    return Observable.just(self.validate(value: value, association: association))
  }
}
