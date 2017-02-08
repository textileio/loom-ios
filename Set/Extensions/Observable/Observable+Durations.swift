import RxSwift
import Sketches

extension ObservableType where Self.E == SketchUpdate<Transition> {
  func updateSketch(durations sketch: Durations) -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> {
    
//    if let added = update.added.first {
//      let addDurationUpdates = self.durations.add(DurationsInput(id: added.id,
//                                                                 duration: stateChange.0.duration))
//      self.mapper.write(addDurationUpdates.0, from: RealmMapper.from)
//      self.mapper.write(addDurationUpdates.1, from: RealmMapper.from)
//    }
//    update.merged.forEach { merge in
//      let mergeDurationUpdates = self.durations.merge(merge.0.id,
//                                                      withId: merge.0.id)
//      self.mapper.write(mergeDurationUpdates.0, from: RealmMapper.from)
//      self.mapper.write(mergeDurationUpdates.1, from: RealmMapper.from)
//    }
    
    var durationsSketch = sketch
    
    return self
      .flatMap { transitionsUpdate -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> in
        
        let addDurationUpdates = transitionsUpdate.added.map { add -> (SketchUpdate<Histogram>, SketchUpdate<Bin>) in

          let input = DurationsInput(id: add.id, duration: add.value)
          return durationsSketch.add(input)
        }
        
        let mergeDurationUpdates = transitionsUpdate.merged.map { merge -> (SketchUpdate<Histogram>, SketchUpdate<Bin>) in
          let result = durationsSketch.merge(merge.0.id, withId: merge.1.id)
          return result
        }
        
        let removeDurationUpdates = transitionsUpdate.removed.map { remove -> (SketchUpdate<Histogram>, SketchUpdate<Bin>) in
          return durationsSketch.remove(byAssociation: remove.id)
        }
        
        var allUpdates = addDurationUpdates
        allUpdates.append(contentsOf: mergeDurationUpdates)
        allUpdates.append(contentsOf: removeDurationUpdates)
        
        return Observable.from(allUpdates)
      }
  }
}
