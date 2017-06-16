import Foundation
import RxSwift

internal class HomeFF1BinNetReducer: SetNetReducer {
  typealias T = Place

  func reduce(feature: SetFeature) -> SketchUpdate<Place> {
    var update = SketchUpdate<Place>()
    guard
      let value = feature.values.first,
      value == 1.0,
      let bin = feature.vector.first,
      let placeId = feature.association
      else { return update }
    let set = SetSDK.instance

    // If there's an existing home place, re-execute the model with it
    // to see if the result is still more homeish
    var existingBin: Double = 0
    let homes = set.placesSketch.find(byLabel: "home")
    if let home = homes.first {
      if home.id == placeId {
        existingBin = 1.0
      } else {
        let result = set.featureState.generate(coreTypes: set.homeFF1BinNet.config.coreFeatureTypes,
                                               placeId: home.id)
        var features: [SetFeature] = []
        for (_, feature) in result.state {
          if let feature = feature {
            features.append(feature)
          }
        }
        if let log = set.homeFF1BinNet.execute(collection: SetFeatureCollection(features: features, created: result.updated)) {
          existingBin = log.output?.vector.first ?? 0
        }
      }
    }

    if bin > existingBin {
      update = set.placesSketch.add(label: "home", id: placeId, unique: true)
    }

    return update
  }

}
