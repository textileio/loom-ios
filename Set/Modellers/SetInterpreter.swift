//
// Created by Carson Farmer on 8/31/17.
// Copyright (c) 2017 Set. All rights reserved.
//

import Foundation

internal protocol SetInterpreter {

    private(set) var logs: [SetInterpreterLog]
    private let inputVectorLength: Int
    private let vectorMask: [Int]
    private let network: Model

    let config: SetNetConfiguration

    lazy private(set) var localLogUpdates: Observable<SketchUpdate<SetInterpreterLog>> = self.latestLocalLogUpdate
            .asObservable()
            .filter { $0 != nil }
            .map { $0! }
            .share()
    private let latestLocalLogUpdate: Variable<SketchUpdate<SetInterpreterLog>?> = Variable(nil)

    lazy private(set) var remoteLogUpdates: Observable<SketchUpdate<SetInterpreterLog>> = self.latestRemoteLogUpdate
            .asObservable()
            .filter { $0 != nil }
            .map { $0! }
            .share()
    private let latestRemoteLogUpdate: Variable<SketchUpdate<SetInterpreterLog>?> = Variable(nil)

    lazy private(set) var layerData: Observable<SetLayerData> = self.latestLayerData
            .asObservable()
            .filter { $0 != nil }
            .map { $0! }
            .share()
    private let latestLayerData: Variable<SetLayerData?> = Variable(nil)

    lazy private(set) var optimizerData: Observable<SetOptimizerData> = self.latestOptimizerData
            .asObservable()
            .filter { $0 != nil }
            .map { $0! }
            .share()
    private let latestOptimizerData: Variable<SetOptimizerData?> = Variable(nil)

    init(configuration: SetNetConfiguration, layerData: [SetLayerData] = [], optimizerData: SetOptimizerData? = nil, logs: [SetInterpreterLog] = []) {
        self.config = configuration
        self.logs = logs

        // Build the vector mask
        let mask: [Int] = self.config.mask()
        self.vectorMask = mask
        self.inputVectorLength = mask.filter { $0 == 1 }.count
        guard config.layers.count > 0 else {
            fatalError("Net missing layers")
        }

        // Create the model
        self.network = Model(inputSize: inputVectorLength, optimizer: config.optimizer)

        // Load persisted optimizer data
        if let optimizerData = optimizerData,
           let optimizer = config.optimizer {
            let cache: [[Matrix<Double>]] = optimizerData.version == config.version ? optimizerData.cache.map { $0.map { Matrix<Double>($0) } } : []
            optimizer.initialize(iterations: optimizerData.iterations, cache: cache)
        }

        // Load persisted layer data
        for (i, layer) in config.layers.enumerated() {
            if let data = layerData.first(where: { $0.order == i }) {
                let weights = data.version == config.version ? data.weights.map { Matrix<Double>($0) } : nil
                self.network.add(layer: layer, id: data.id, weights: weights)
                continue
            }
            self.network.add(layer: layer)
        }
    }

    func execute(collection: SetFeatureCollection) -> SetInterpreterLog? {
        let input = collection.toVector(withMask: self.vectorMask)
        guard input.count == inputVectorLength else { return nil }

        // Feed collection vector into the network
        let result = network.predict(input: [input])

        // Get the output bins and interpret the result values
        guard
                let output = result.last,
                let interpretation = config.interpret(collection: collection, output: output)
                else { return nil }

        // Create the feature that will be passed to the global state for others to consume
        let feature = SetFeature(name: config.name,
                created: collection.created,
                header: config.header,
                values: interpretation.values,
                vector: output,
                version: config.version,
                association: interpretation.association)

        // Create a log
        return SetInterpreterLog(name: config.name, created: collection.created, input: collection, output: feature)
    }

    func feed(collection: SetFeatureCollection) -> SetFeature? {

        // Execute the model
        guard let log = execute(collection: collection) else { return nil }

        // Create an update
        var update = SketchUpdate<SetInterpreterLog>()
        update.added.insert(log)

        if config.capabilities.contains(.update) && config.optimizer != nil {
            // Append log to local in-mem storage
            logs.append(log)
        }

        // Send local update
        latestLocalLogUpdate.value = update

        if config.capabilities.contains(.log) {
            // Send remote update
            latestRemoteLogUpdate.value = update
        }

        return log.output
    }

    func validate(value: Double, date: Date, association: String?) {
        guard
                /* Not needed until we add learning back in
                let optimizer = network.optimizer,
                */
                config.capabilities.contains(.update)
                else { return }

        let validatedLogs = config.validate(logs: logs, value: value, date: date, association: association)

        var remoteUpdate = SketchUpdate<SetInterpreterLog>()
        var inputs: [[Double]] = []
        var targets: [[Double]] = []
        for log in validatedLogs {
            guard let output = log.output else { continue }
            remoteUpdate.changed.insert(log)

            inputs.append(log.input.toVector(withMask: vectorMask))
            targets.append(log.correction?.vector ?? output.vector)
        }

        /* NOTE: Learning is disabled until we're confident the model is working
        // Back-propagate with the corrected output
        if inputs.count > 0 && targets.count == inputs.count {
          network.train(input: Matrix<Double>(inputs), target: Matrix<Double>(targets))

          // Update stored optimizer data
          let cache = optimizer.cache.map { $0.map { SetNetUtils.doubles(fromMatrix: $0) } }
          latestOptimizerData.value = SetOptimizerData(name: config.name, iterations: optimizer.iterations, cache: cache, version: config.version)

          // Update stored layer data
          for (i, layer) in network.layers.enumerated() {
            let weights = layer.weights.map { SetNetUtils.doubles(fromMatrix: $0) }
            latestLayerData.value = SetLayerData(name: config.name, id: layer.id, weights: weights, order: i, version: config.version)
          }
        }
        */

        // Send remote update with corrected logs
        if config.capabilities.contains(.log) {
            latestRemoteLogUpdate.value = remoteUpdate
        }

        // Delete existing logs from local storage.
        var localUpdate = SketchUpdate<SetInterpreterLog>()
        for log in logs {
            localUpdate.removed.insert(log)
        }
        latestLocalLogUpdate.value = localUpdate
        logs.removeAll()
    }

}