import Foundation
import RxSwift

//extension ObservableType where Self.E == GPSDwellSummary {
//  func validate(net: NeuralNet) -> Observable<Void> {
//    return self
//      .flatMap { dwellSummary in
//        return Observable.just(net.validate(value: dwellSummary.duration, date: dwellSummary.endTimestamp, association: dwellSummary.place.id))
//      }
//  }
//}
//
//extension ObservableType where Self.E == SketchUpdate<InterpreterLog> {
//  func reduce<T: Sketchable>(with reducer: AnyNeuralNetReducer<T>) -> Observable<SketchUpdate<T>> {
//    return self
//      .flatMap { update -> Observable<SketchUpdate<T>> in
//        guard
//          let added = update.added.first,
//          let output = added.output
//          else { return Observable.empty() }
//        return reducer.reduce(feature: output)
//      }
//  }
//}
