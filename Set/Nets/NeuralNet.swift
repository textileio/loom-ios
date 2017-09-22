import Foundation
import RxSwift

internal protocol NeuralNetConfiguration {
  var layers: [Layer] { get }
  var optimizer: Optimizer? { get }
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

internal class NeuralNet {

  static func header(length: Int) -> [String] {
    var header: [String] = Array(repeating: "", count: length)
    for i in 0..<header.count {
      header[i] = String(i)
    }
    return header
  }

  let model: Sequential
  let configuration: NeuralNetConfiguration

  lazy private(set) var layerData: Observable<LayerData> = self.latestLayerData
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
    .share()
  private let latestLayerData: Variable<LayerData?> = Variable(nil)

  lazy private(set) var optimizerData: Observable<OptimizerData> = self.latestOptimizerData
    .asObservable()
    .filter { $0 != nil }
    .map { $0! }
    .share()
  private let latestOptimizerData: Variable<OptimizerData?> = Variable(nil)

  init(configuration: NeuralNetConfiguration, version: Int, layerData: [LayerData] = [], optimizerData: OptimizerData? = nil) {
    guard configuration.layers.count > 0 else {
      fatalError("Net missing layers")
    }
    self.configuration = configuration

    // Create the model
    let length = configuration.mask.flatMap { $0 }.filter { $0 == 1 }.count
    model = Sequential(inputSize: length, optimizer: configuration.optimizer)

    // Load persisted optimizer data
    if let optimizerData = optimizerData,
       let optimizer = configuration.optimizer {
      let cache: [[Matrix<Double>]] = optimizerData.version == version ? optimizerData.cache.map {
        $0.map { Matrix<Double>($0) }
      } : []
      optimizer.initialize(iterations: optimizerData.iterations, cache: cache)
    }

    // Load persisted layer data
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

  func execute(collection: FeatureCollection) -> [Double]? {
    let input = collection.toVector(withMask: configuration.mask)

    // Feed collection vector into the network
    let result = model.predict(input: [input])

    return result.last
  }

//  func validate(value: Double, date: Date, association: String?) {
//    guard
//          /* Not needed until we add learning back in
//          let optimizer = network.optimizer,
//          */
//          configuration.capabilities.contains(.update)
//      else { return }
//
//    let validatedLogs = configuration.validate(logs: logs, value: value, date: date, association: association)
//
//    var remoteUpdate = SketchUpdate<InterpreterLog>()
//    var inputs: [[Double]] = []
//    var targets: [[Double]] = []
//    for log in validatedLogs {
//      guard let output = log.output else { continue }
//      remoteUpdate.changed.insert(log)
//
//      inputs.append(log.input.toVector(withMask: vectorMask))
//      targets.append(log.correction?.vector ?? output.vector)
//    }
//
//    /* NOTE: Learning is disabled until we're confident the model is working
//    // Back-propagate with the corrected output
//    if inputs.count > 0 && targets.count == inputs.count {
//      network.train(input: Matrix<Double>(inputs), target: Matrix<Double>(targets))
//
//      // Update stored optimizer data
//      let cache = optimizer.cache.map { $0.map { SetNetUtils.doubles(fromMatrix: $0) } }
//      latestOptimizerData.value = SetOptimizerData(name: configuration.name, iterations: optimizer.iterations, cache: cache, version: configuration.version)
//
//      // Update stored layer data
//      for (i, layer) in network.layers.enumerated() {
//        let weights = layer.weights.map { SetNetUtils.doubles(fromMatrix: $0) }
//        latestLayerData.value = SetLayerData(name: configuration.name, id: layer.id, weights: weights, order: i, version: configuration.version)
//      }
//    }
//    */
//
//    // Send remote update with corrected logs
//    if configuration.capabilities.contains(.log) {
//      latestRemoteLogUpdate.value = remoteUpdate
//    }
//
//    // Delete existing logs from local storage.
//    var localUpdate = SketchUpdate<InterpreterLog>()
//    for log in logs {
//      localUpdate.removed.insert(log)
//    }
//    latestLocalLogUpdate.value = localUpdate
//    logs.removeAll()
//  }

}

internal struct NeuralNetUtils {

  static func doubles(fromMatrix matrix: Matrix<Double>) -> [[Double]] {
    return stride(from: 0, to: matrix.elements.count, by: matrix.columns).map {
      Array(matrix.elements[$0..<min($0 + matrix.columns, matrix.elements.count)])
    }
  }
}
