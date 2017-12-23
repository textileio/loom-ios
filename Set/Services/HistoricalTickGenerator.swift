import Foundation

internal final class HistoricalTickGenerator: TickGenerator {
  let instance: SetSDK

  let start: Date
  let end: Date
  let wifiOnly: Bool

  var request = StreamRequest()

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
    instance.apiClient.getStreamData(start: start, stop: end, types: .tick)
      .subscribe(onNext: { [weak self] request in
        self?.request = request
        self?.play(from: 0)
      })
      .disposed(by: disposeBag)
  }

  func play(from: Int) {
    guard let tick: Tick = request.ticks[safe: from] else {
      return
    }
    if wifiOnly {
      switch tick.type {
      case .gpsVisit, .gpsRoute:
        play(from: from + 1)
        return
      default:
        break
      }
    }
    ManualNowProvider.currentDate = tick.created
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
      let streamDataTick = StreamData(
        id: tick.streamId,
        type: tick.streamType.rawValue,
        timestamp: tick.streamTimestamp,
        sdkVersion: SetSDK.instance.version,
        data: tick.encodeStreamData()
      )
      self.instance.tickQueue.enqueue(item: streamDataTick)
      self.instance.processTicks {
        self.play(from: from + 1)
      }
    }
  }

}
