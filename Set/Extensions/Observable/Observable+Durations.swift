import RxSwift
import Sketches

extension ObservableType where Self.E == (SketchUpdate<Transition>, (SetState, SetState)) {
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
      .flatMap { transitionsUpdate, checkOutInUpdate -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> in
        let addDurationUpdates: (SketchUpdate<Histogram>, SketchUpdate<Bin>)?
        if let added = transitionsUpdate.added.first {
          addDurationUpdates = durationsSketch.add(DurationsInput(id: added.id, duration: checkOutInUpdate.0.duration))
        } else {
          addDurationUpdates = nil
        }
        
        let mergeDurationUpdates = transitionsUpdate.merged.map { merge in
          return durationsSketch.merge(merge.0.id, withId: merge.0.id)
        }
        
        var allUpdates = mergeDurationUpdates
        
        if let addDurationUpdates = addDurationUpdates {
          allUpdates.append(addDurationUpdates)
        }
        
        return Observable.from(allUpdates)
      }
  }
}

extension ObservableType where Self.E == SketchUpdate<Transition> {
  
}
