import Foundation
import RxSwift
import Sketches

extension ObservableType where Self.E == SketchUpdate<Place> {
  func updateSketch(occurrences sketch: Occurrences) -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> {
    
//    if let added = update.added.first {
//      let addOccurrenceUpdates = self.occurrences.add(OccurrencesInput(id: added.id,
//                                                                       date: added.lastUpdate))
//      self.mapper.write(addOccurrenceUpdates.0, from: RealmMapper.from)
//      self.mapper.write(addOccurrenceUpdates.1, from: RealmMapper.from)
//    }
//    update.merged.forEach { merge in
//      let mergeOccurrenceUpdates = self.occurrences.merge(merge.0.id,
//                                                          withId: merge.0.id)  <<<---- BUG WITH REPEATED 0 ITEM??
//      self.mapper.write(mergeOccurrenceUpdates.0, from: RealmMapper.from)
//      self.mapper.write(mergeOccurrenceUpdates.1, from: RealmMapper.from)
//    }
    
    var occurrencesSketch = sketch
    
    return self
      .flatMap { placesSketchUpdate -> Observable<(SketchUpdate<Histogram>, SketchUpdate<Bin>)> in
        
        let addOccurrenceUpdates: (SketchUpdate<Histogram>, SketchUpdate<Bin>)?
        if let added = placesSketchUpdate.added.first {
          let input = OccurrencesInput(id: added.id, date: added.lastUpdate, type: .occurrences)
          addOccurrenceUpdates = occurrencesSketch.add(input)
        } else {
          addOccurrenceUpdates = nil
        }
        
        let mergeOccurrenceUpdates = placesSketchUpdate.merged.map { merge in
          return occurrencesSketch.merge(merge.0.id, withId: merge.1.id) // WHY IS THIS MUTATING AND ADD ISN'T?
        }
        
        // TODO: Is there any reason to merge the updates from add and merge here instead of concatenating them?
        
        var allUpdates = mergeOccurrenceUpdates
        
        if let addOccurrenceUpdates = addOccurrenceUpdates {
          allUpdates.append(addOccurrenceUpdates)
        }
        
        return Observable.from(allUpdates)
        
        // Why are all these just being written as new? SHouldn't we be insterting for add and updating/deleting for merge?
        
//        guard let added = placesSketchUpdate.added.first else { return Observable.empty() }
//        let state = SetState()
//        state.id = added.predictedParent
//        state.start = added.lastUpdate
//        state.end = added.lastUpdate
//        return checkOutIn.add(state)
      }
      .shareReplay(0)
  }
}
