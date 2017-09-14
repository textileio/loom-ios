import Foundation
import RxSwift
import UIKit

/// 1-hot encoded UIApplicationState
internal class ApplicationFeature: FeatureProducer {
  typealias E = UIApplicationState

  let state: Variable<UIApplicationState?> = Variable(nil)
  let output: Variable<Feature?> = Variable(nil)

  var name = "application"
  var header = UIApplicationState.header

  func produce(atDate date: Date = now) -> (UIApplicationState, Feature)? {
    let state: UIApplicationState = UIApplication.shared.applicationState
    let vector: [Double] = state.encode()

    return (
      state,
      Feature(name: name, created: now, header: header, vector: vector, version: version)
    )
  }

}
