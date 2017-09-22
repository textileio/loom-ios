import Foundation
import RxSwift

internal final class HomeWorkFF3BinNeuralNet: NeuralNet, FeatureInterpreter, InterpreterLogSyncer {
  static let name: String = "home_work_ff_3bin"
  static let version: Int = 6

  typealias T = (Bool, Bool)
  typealias V = CurrentPlace

  let state: Variable<((Bool, Bool), Feature)?> = Variable(nil)

  var name: String = HomeWorkFF3BinNeuralNet.name
  let header: [String] = NeuralNet.header(length: 3)
  let version: Int = HomeWorkFF3BinNeuralNet.version

  lazy private(set) var logs: Observable<SketchUpdate<InterpreterLog>> = self.latestLog.filterAndShare()
  let latestLog: Variable<SketchUpdate<InterpreterLog>?> = Variable(nil)

  convenience init() {
    let configuration = HomeWorkFF3BinNeuralNetConfig()
    self.init(configuration: configuration, version: HomeWorkFF3BinNeuralNet.version)
  }

  func interpret(input: CurrentPlace, output: [Double]) -> ((Bool, Bool)?, String?) {
    guard let home = output[safe: 0],
          let work = output[safe: 1]
      else {
      return (nil, nil)
    }
    let state: (Bool, Bool) = (home > 0.95, work > 0.95)

    return (state, input.id)
  }
}
