//
// Internal Protocol for specifying the configuration of arbitrary Transformers
//

import Foundation

internal enum TransformerCapability {
    case log
    case update
}

internal protocol InterpreterConfiguration {
    /// Custom name given to this particular transformer/model/neural net
    var name: String { get }
    /// Header for vector labels for persistence and storage
    var header: [String] { get }
    /// Version number for tracking different transformation configurations
    var version: Int { get }
    /// Core set of FeatureTypes required by the associated transformer
    var coreFeatureTypes: [FeatureType] { get }
    /// Additional set of dynamic features required by the associated transformer
    var dynamicFeatureTypes: [(String, Int)] { get } // Dynamic feature type name, vector length
    /// An array of feature vector masks. AKA an array of (FeatureType, [Int]) tuples
    var columnMasks: [FeatureVectorMask] { get }
    /// The size of the resulting output vector after transformation of inputs
    var outputVectorSize: Int { get }
    /// Method to interpret input transformation.
    func interpret(collection: SetFeatureCollection, output: FeatureVector) -> (association: String?, values: [Double])?
    /// Method for validating transformation.
    func validate(logs: [SetInterpreterLog], value: Double, date: Date, association: String?) -> [SetInterpreterLog]
    /// Array of transformer capabilities. Currently supports .train  and/or .log
    var capabilities: [TransformerCapability] { get }
}

extension InterpreterConfiguration {
    /// Generate mask vector from specified column masks array.
    func mask() -> [Int] {
        var mask: [Int] = []
        let allTypes = coreFeatureTypes.map { ($0.rawValue, $0.vectorLength) } + dynamicFeatureTypes.map { $0 }
        for type in allTypes {
            if let column = columnMasks.first(where: { $0.type.rawValue == type.0 }) {
                guard column.mask.count == type.1 else {
                    fatalError("Found mask with incorrect vector size")
                }
                mask += column.mask
            } else {
                mask += [Int](repeating: 1, count: type.1)
            }
        }
        return mask
    }

    /// Method to interpret input transformation to useful output. By default, this is a simple 'identity' function.
    /// For example, this method may be used to convert probabilities to discrete 'bins' or decisions.
    func interpret(collection: SetFeatureCollection, output: FeatureVector) -> (association: String?, values: [Double])? {
        return (association: nil, values: output)
    }

    /// Method for validating transformation. By default, this simply returns an empty array.
    func validate(logs: [SetInterpreterLog], value: Double, date: Date, association: String?) -> [SetInterpreterLog] {
        return []
    }
}