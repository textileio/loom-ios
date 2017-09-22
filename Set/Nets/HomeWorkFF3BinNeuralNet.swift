import Foundation
import RxSwift

internal final class HomeWorkFF2BinNeuralNet: NeuralNet, FeatureInterpreter, InterpreterLogSyncer {
  static let name: String = "homeWorkFF3Bin"
  static let version: Int = 6

  struct Value {
    let place: CurrentPlace
    let isHome: Bool
    let isWork: Bool
  }

  typealias T = Value
  typealias V = CurrentPlace

  let state: Variable<(Value, Feature)?> = Variable(nil)

  var name: String = HomeWorkFF2BinNeuralNet.name
  let header: [String] = NeuralNet.header(length: 2)
  let version: Int = HomeWorkFF2BinNeuralNet.version

  lazy private(set) var logs: Observable<SketchUpdate<InterpreterLog>> = self.latestLog.filterAndShare()
  let latestLog: Variable<SketchUpdate<InterpreterLog>?> = Variable(nil)

  convenience init() {
    let configuration = HomeWorkFF2BinNeuralNetConfig()
    self.init(configuration: configuration, version: HomeWorkFF2BinNeuralNet.version)
  }

  func interpret(input: CurrentPlace, output: [Double]) -> (Value?, String?) {
    guard let home = output[safe: 0],
          let work = output[safe: 1]
      else {
      return (nil, nil)
    }

    return (
      Value(place: input, isHome: home > 0.95, isWork: work > 0.95),
      input.id)
  }
}
