import Foundation
import RxSwift

internal class HomeWorkFF3BinNetReducer: NeuralNetReducer {
  typealias T = Label

  func reduce(feature: Feature) -> SketchUpdate<Label> {
    var update = SketchUpdate<Label>()
//    guard
//      feature.values[0] == 1.0 || feature.values[1] == 1.0,
//      let placeId = feature.association
//      else { return update }
//    let set = SetSDK.instance
//
//    /** skip setting work label for now
//    if feature.values[1] == 1.0 && feature.values[0] != 1.0 {
//      // Place is Work and is NOT Home
//      update = set.placesSketch.add(label: "work", id: placeId, unique: true)
//    }
//    else */
//    if let homeVector = feature.vector.first, feature.values[0] == 1.0 {
//
//      // If there's an existing home place, re-execute the model with it
//      // to see if the result is still more homeish
//      var existingBin: Double = 0
//      if let home = set.labelsSketch.find(byText: "home").first {
//        if home.id == placeId {
//          existingBin = 1.0
//        } else {
//          let result = set.featureManager.generate(coreTypes: set.homeWorkFF3BinNet.config.coreFeatureTypes,
//                                                   placeId: home.id)
//          var features: [Feature] = []
//          for (_, feature) in result.state {
//            features.append(feature)
//          }
//          if let log = set.homeWorkFF3BinNet.execute(collection: FeatureCollection(features: features, created: result.updated)) {
//            existingBin = log.output?.vector.first ?? 0
//          }
//        }
//      }
//
//      if homeVector > existingBin {
//        update = set.labelsSketch.add(text: "home", id: placeId, unique: true)
//      }
//
//    }
    return update
  }

}
