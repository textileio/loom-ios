import Foundation
import RxSwift
import RealmSwift

internal protocol NeuralNetConfiguration {
  var layers: [Layer] { get }
  var mask: [[Int]] { get }
}

extension NeuralNetConfiguration {

  func getMask() -> [Int] {
    var result: [Int] = []
    for row in mask {
      result.append(contentsOf: row)
    }
    return result
  }
}

internal class NeuralNet: FeatureConfiguration {

  static func header(length: Int) -> [String] {
    var header: [String] = Array(repeating: "", count: length)
    for i in 0..<header.count {
      header[i] = String(i)
    }
    return header
  }

  let name: String
  let header: [String]
  let version: Int

  let realm: Realm?
  let model: Sequential
  let optimizer: Optimizer!
  let configuration: NeuralNetConfiguration

  lazy private(set) var layerData: Observable<LayerData> = self.latestLayerData
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
    .share()
  let latestLayerData: Variable<LayerData?> = Variable(nil)

  lazy private(set) var optimizerData: Observable<OptimizerData> = self.latestOptimizerData
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
    .share()
  let latestOptimizerData: Variable<OptimizerData?> = Variable(nil)

  init(realm: Realm? = nil, configuration: NeuralNetConfiguration, name: String, length: Int, version: Int, optimizer: Optimizer? = nil) {
    guard configuration.layers.count > 0 else {
      fatalError("Net missing layers")
    }
    self.realm = realm
    self.configuration = configuration
    self.name = name
    header = NeuralNet.header(length: length)
    self.version = version
    self.optimizer = optimizer

    // Create the model
    let inputSize = configuration.mask.flatMap { $0 }.filter { $0 == 1 }.count
    model = Sequential(inputSize: inputSize, optimizer: optimizer)

    // Load persisted optimizer data
    if let optimizer = optimizer,
       let optimizerData: OptimizerData = realm?.objects(RealmOptimizerData.self)
        .filter("name == %@", name)
        .map({ OptimizerData(persisted: $0)}).first {
      let cache: [[Matrix<Double>]] = optimizerData.version == version ? optimizerData.cache.map {
        $0.map { Matrix<Double>($0) }
      } : []
      optimizer.initialize(iterations: optimizerData.iterations, cache: cache)
    }

    // Load persisted layer data
    let layerData: [LayerData] = realm?.objects(RealmLayerData.self)
      .filter("name == %@", name)
      .map { LayerData(persisted: $0) } ?? []
    for (i, layer) in configuration.layers.enumerated() {
      if let data = layerData.first(where: { $0.order == i }) {
        let weights = data.version == version ? data.weights.map {
          Matrix<Double>($0)
        } : nil
        model.add(layer: layer, id: data.id, weights: weights)
        continue
      }
      model.add(layer: layer)
    }
  }

  // Get a predection from the model
  func getVector(withCollection collection: FeatureCollection) -> [Double]? {
    let input = collection.toVector(withMask: configuration.mask)
    let result = model.predict(input: [input])
    return result.last
  }

  // Back-propagate with the corrected output
  func train(inputs: [[Double]], targets: [[Double]]) {
    if inputs.count > 0 && targets.count == inputs.count {
      model.train(input: Matrix<Double>(inputs), target: Matrix<Double>(targets))

      // Update stored optimizer data
      let cache = optimizer.cache.map { $0.map { NeuralNetUtils.doubles(fromMatrix: $0) } }
      latestOptimizerData.value = OptimizerData(name: name, iterations: optimizer.iterations, cache: cache, version: version)

      // Update stored layer data
      for (i, layer) in model.layers.enumerated() {
        let weights = layer.weights.map { NeuralNetUtils.doubles(fromMatrix: $0) }
        latestLayerData.value = LayerData(name: name, id: layer.id, weights: weights, order: i, version: version)
      }
    }
  }
}

internal struct NeuralNetUtils {
  static func doubles(fromMatrix matrix: Matrix<Double>) -> [[Double]] {
    return stride(from: 0, to: matrix.elements.count, by: matrix.columns).map {
      Array(matrix.elements[$0..<min($0 + matrix.columns, matrix.elements.count)])
    }
  }
}
