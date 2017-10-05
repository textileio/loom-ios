import Foundation

internal protocol FeatureConfiguration {
  var name: String { get }
  var header: [String] { get }
  var version: Int { get }
}

extension FeatureConfiguration {
  var version: Int { return 1 }
}

internal protocol FeatureProducer: StateProducer, FeatureConfiguration {
  associatedtype T
}

extension FeatureProducer where E == (T, Feature) {

  func value() -> T? {
    return state.value?.0
  }

  func feature() -> Feature? {
    return state.value?.1
  }

  func toFeature(_ vector: [Double], header: [String]? = nil, date: Date, association: String? = nil) -> Feature {
    return Feature(name: name, created: date, header: header ?? self.header, vector: vector, version: version, association: association)
  }
}

extension FeatureProducer where E == (T, Feature), I == FeatureProducerInput {

  func update(_ input: FeatureProducerInput?) {
    if let input = input {
      state.value = produce(input: input)
    } else {
      state.value = nil
    }
  }

}

internal protocol SketchFeatureProducer: FeatureProducer {
  associatedtype S: Sketch
  var source: S { get }
  init(source: S)
}

internal protocol SketchSketchFeatureProducer: FeatureProducer {
  associatedtype S: SketchSketch
  var source: S { get }
  init(source: S)
}
