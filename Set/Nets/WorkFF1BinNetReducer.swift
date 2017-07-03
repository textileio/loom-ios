import Foundation
import RxSwift

internal class WorkFF1BinNetReducer: SetNetReducer {
  typealias T = Place

  func reduce(feature: SetFeature) -> SketchUpdate<Place> {
    var update = SketchUpdate<Place>()
    guard
      let value = feature.values.first,
      let bin = feature.vector.first,
      let placeId = feature.association
      else { return update }
    let set = SetSDK.instance

    guard
      let here = set.placesSketch.find(byId: placeId)
    else { return update }

    // new work label, wont override other labels
    if bin >= 0.99, here.label == nil {
      update = set.placesSketch.add(label: "work", id: placeId, unique: false)
    } else if bin < 0.97, let label = here.label, label == "work" {
      // delete work label if drops below reasonable number
      update = set.placesSketch.add(label: nil, id: placeId)
    }
    return update
  }
  
}
