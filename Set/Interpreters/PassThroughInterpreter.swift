import Foundation

internal final class PassThroughInterpreter: FeatureInterpreter, InterpreterLogSyncer {
  typealias T = Date
  typealias V = Date

  let state: Variable<(Date, Feature)?> = Variable(nil)

  let name = "passThrough"
  let header: [String] = []

  let realmSyncer: RealmSyncer

  init(realmSyncer: RealmSyncer) {
    self.realmSyncer = realmSyncer
  }

  func interpret(input: Date, output: [Double]) -> (Date?, String?) {
    return (input, nil)
  }

  func getHeader(collection: FeatureCollection) -> [String] {
    return collection.getHeader()
  }
}
