import Foundation
import RealmSwift

internal protocol NeuralNetConfiguration {
  var layers: [Layer] { get }
  var mask: [[Int]] { get }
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

  let realmMapper: RealmMapper
  let realmSyncer: RealmSyncer
  let featureState: FeatureState

  let model: Sequential
  let optimizer: Optimizer!
  let configuration: NeuralNetConfiguration

  init(realmMapper: RealmMapper,
       realmSyncer: RealmSyncer,
       featureState: FeatureState,
       configuration: NeuralNetConfiguration,
       name: String,
       length: Int,
       version: Int,
       optimizer: Optimizer? = nil) {
    guard configuration.layers.count > 0 else {
      fatalError("Net missing layers")
    }
    self.realmMapper = realmMapper
    self.realmSyncer = realmSyncer
    self.featureState = featureState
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
       let optimizerData: OptimizerData = realmMapper.realm.objects(RealmOptimizerData.self)
        .filter("name == %@", name)
        .map({ OptimizerData(persisted: $0)}).first {
      let cache: [[Matrix<Double>]] = optimizerData.version == version ? optimizerData.cache.map {
        $0.map { Matrix<Double>(unpack: $0) }
      } : []
      optimizer.initialize(iterations: optimizerData.iterations, cache: cache)
    }

    // Load persisted layer data
    let layerData: [LayerData] = realmMapper.realm.objects(RealmLayerData.self)
      .filter("name == %@", name)
      .map { LayerData(persisted: $0) }
    for (i, layer) in configuration.layers.enumerated() {
      if let data = layerData.first(where: { $0.order == i }) {
        let weights = data.version == version ? data.weights.map {
          Matrix<Double>(unpack: $0)
        } : nil
        model.add(layer: layer, id: data.id, weights: weights)
        continue
      }
      model.add(layer: layer)
    }
  }

  // Back-propagate with the corrected output
  func train(inputs: [[Double]], targets: [[Double]]) {
    if inputs.count > 0 && targets.count == inputs.count {
      model.train(input: Matrix<Double>(unpack: inputs),
                  target: Matrix<Double>(unpack: targets))

      // Update stored optimizer data
      let cache = optimizer.cache.map { $0.map { NeuralNetUtils.doubles(fromMatrix: $0) } }
      let optimizerData = OptimizerData(name: name, iterations: optimizer.iterations, cache: cache, version: version)
      realmMapper.write(optimizerData)

      // Update stored layer data
      for (i, layer) in model.layers.enumerated() {
        let weights = layer.weights.map { NeuralNetUtils.doubles(fromMatrix: $0) }
        let layerData = LayerData(name: name, id: layer.id, weights: weights, order: i, version: version)
        realmMapper.write(layerData)
      }
    }
  }
}

internal struct NeuralNetUtils {
  static func doubles(fromMatrix matrix: Matrix<Double>) -> [[Double]] {
    return stride(from: 0, to: matrix.grid.count, by: matrix.columns).map {
      Array(matrix.grid[$0..<min($0 + matrix.columns, matrix.grid.count)])
    }
  }
}
