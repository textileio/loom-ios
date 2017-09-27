//
//  RxCLLocationManagerDelegateProxy.swift
//  RxExample
//
//  Created by Carlos García on 8/7/15.
//  Copyright © 2015 Krunoslav Zaher. All rights reserved.
//

import CoreLocation

class RxCLLocationManagerDelegateProxy
  : DelegateProxy<CLLocationManager, CLLocationManagerDelegate>
    , DelegateProxyType
    , CLLocationManagerDelegate {

  init(parentObject: CLLocationManager) {
    super.init(parentObject: parentObject, delegateProxy: RxCLLocationManagerDelegateProxy.self)
  }

  static func registerKnownImplementations() {
    self.register { RxCLLocationManagerDelegateProxy(parentObject: $0) }
  }

  internal lazy var didUpdateLocationsSubject = PublishSubject<[CLLocation]>()
  internal lazy var didFailWithErrorSubject = PublishSubject<Error>()

  class func currentDelegate(for object: ParentObject) -> CLLocationManagerDelegate? {
    return object.delegate
  }

  class func setCurrentDelegate(_ delegate: CLLocationManagerDelegate?, to object: ParentObject) {
    object.delegate = delegate
  }

  func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
    _forwardToDelegate?.locationManager?(manager, didUpdateLocations: locations)
    didUpdateLocationsSubject.onNext(locations)
  }

  func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
    _forwardToDelegate?.locationManager?(manager, didFailWithError: error)
    didFailWithErrorSubject.onNext(error)
  }

  deinit {
    self.didUpdateLocationsSubject.on(.completed)
    self.didFailWithErrorSubject.on(.completed)
  }
}
