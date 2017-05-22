import Foundation
import RxSwift

internal final class SetModel {

  lazy private(set) var input: Observable<SetFeatureCollection> = self.latestInput
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
    .share()

  private let latestInput: Variable<SetFeatureCollection?> = Variable(nil)

  let name: String
  let featureTypes: [FeatureTypes]

  init(name: String, fromTypes types: FeatureTypes...) {
    self.name = name
    self.featureTypes = types
  }

  init(name: String, fromTypes types: [FeatureTypes]) {
    self.name = name
    self.featureTypes = types
  }

  func add(collection: SetFeatureCollection) {
    // Features are received in the order they're requested
    latestInput.value = collection
  }
  
}
