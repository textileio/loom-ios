import Foundation
import RxSwift

internal class HomeWorkFF3BinNetReducer: SetNetReducer {
  typealias T = Cluster

  func reduce(feature: SetFeature) -> SketchUpdate<Cluster> {
    var update = SketchUpdate<Cluster>()
    guard
      feature.values[0] == 1.0 || feature.values[1] == 1.0,
      let placeId = feature.association
      else { return update }
    let set = SetSDK.instance

    if feature.values[1] == 1.0 && feature.values[0] != 1.0 {
      // Place is Work and is NOT Home
      /** skip setting work label for now
      update = set.placesSketch.add(label: "work", id: placeId, unique: true)
      */
    }
    else if let homeVector = feature.vector.first, feature.values[0] == 1.0 {

      // If there's an existing home place, re-execute the model with it
      // to see if the result is still more homeish
      let homes = set.placesSketch.find(byLabel: "home")
      var existingBin: Double = 0
      if let home = homes.first {
        if home.id == placeId {
          existingBin = 1.0
        } else {
          let result = set.featureManager.generate(coreTypes: set.homeWorkFF3BinNet.config.coreFeatureTypes,
                                                   placeId: home.id)
          var features: [SetFeature] = []
          for (_, feature) in result.state {
            features.append(feature)
          }
          if let log = set.homeWorkFF3BinNet.execute(collection: SetFeatureCollection(features: features, created: result.updated)) {
            existingBin = log.output?.vector.first ?? 0
          }
        }
      }

      if homeVector > existingBin {
        update = set.placesSketch.add(label: "home", id: placeId, unique: true)
      }

    }
    return update
  }

}
