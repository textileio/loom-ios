import Foundation

internal final class HistoricalTickGenerator: TickGenerator {
  let instance: SetSDK

  let start: Date
  let end: Date
  let wifiOnly: Bool

  private let disposeBag = DisposeBag()

  init(instance: SetSDK = SetSDK.instance, start: Date, end: Date, wifiOnly: Bool = false) {
    self.instance = instance
    self.start = start
    self.end = end
    self.wifiOnly = wifiOnly
  }

  func generate(type: TickType, completion: @escaping (Tick?) -> Void) {
    completion(nil)
  }

  func query() {
    let scheduler = SerialDispatchQueueScheduler(internalSerialQueueName: "ReplayQueue")
    instance.apiClient.getStreamData(start: start, stop: end)
      .observeOn(scheduler)
      .subscribe(onNext: { [weak self] request in
        self?.play(request, from: 0)
      })
      .disposed(by: disposeBag)
  }

  func play(_ request: StreamRequest, from: Int) {
    guard let tick: Tick = request.ticks[safe: from] else {
      return
    }
    if wifiOnly {
      switch tick.type {
      case .gpsVisit, .gpsRoute:
        self.play(request, from: from + 1)
        return
      default:
        break
      }
    }
    ManualNowProvider.currentDate = tick.created
    instance.handle(tick: tick) {
      Thread.sleep(forTimeInterval: 0.1)
      self.play(request, from: from + 1)
    }
  }

}
