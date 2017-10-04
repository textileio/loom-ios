import Foundation

internal class HomeWorkFF3BinNetReducer: NeuralNetReducer {
  typealias T = Label

  func reduce(feature: Feature) -> SketchUpdate<Label> {
    var update = SketchUpdate<Label>()
    guard
      feature.values[0] == 1.0 || feature.values[1] == 1.0,
      let placeId = feature.association
      else { return update }
    let set = SetSDK.instance

    var targetVector: Double?
    var labelText: String?

    if let homeVector = feature.vector.first, feature.values[0] == 1.0 {
      labelText = "home"
      targetVector = homeVector
    } else if let workVector = feature.vector.last, feature.values[1] == 1.0 {
      labelText = "work"
      targetVector = workVector
    }

    if let targetVector = targetVector, let labelText = labelText {
      // Place is Work and is NOT Home

      // If there's an existing home place, re-execute the model with it
      // to see if the result is still more homeish
      var existingBin: Double = 0
      if let label = set.labelsSketch.find(byText: labelText).first {
        if label.association == placeId {
          // all good, no change
          return update
        } else {
          let result = set.featureManager.generate(coreTypes: set.homeWorkFF3BinNet.config.coreFeatureTypes,
                                                   placeId: label.id)
          var features: [Feature] = []
          for (_, feature) in result.state {
            features.append(feature)
          }
          if let log = set.homeWorkFF3BinNet.execute(collection: FeatureCollection(features: features, created: result.updated)) {
            if labelText == "work" {
              existingBin = log.output?.vector.last ?? 0
            } else if labelText == "home" {
              existingBin = log.output?.vector.first ?? 0
            }
          }

          // A sigmoid function decay from 0->360 days, 15% decay by 360 days of inactivity
          // https://imgur.com/a/cF7lV
          let halfLife = 360.0
          let daysOld = now.timeIntervalSince(label.updated) / (3600 * 24.0)
          let xShift = 12 * (daysOld / (2*halfLife))
          let sigmoidF = daysOld > halfLife ? 0.5 : 1 - (1 / (1 + exp(-(xShift - 6))))

          existingBin *= sigmoidF

        }
      }

      if targetVector > existingBin {
        update = set.labelsSketch.add(text: labelText, id: placeId, unique: true)
      }

    }

    return update
  }

}
