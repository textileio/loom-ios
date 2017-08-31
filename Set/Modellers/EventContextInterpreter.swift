import Foundation

/// Protocol for Event Context Transformer(s)
internal final class EventContextConfiguration: InterpreterConfiguration {
    let name = "event_context_transformer"
    let header = ["event_context_matched"]
    let coreFeatureTypes: [FeatureType] = [.currentTime, .partOfDay]
    let dynamicFeatureTypes: [(String, Int)] = []
    let columnMasks: [FeatureVectorMask] = [
        (type: .currentTime, mask: [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0]),
        (type: .partOfDay, mask: [1, 1, 1, 1])
    ]
    let version = 1
    let outputVectorSize = 2
    let capabilities: [TransformerCapability] = [.update, .log]
}