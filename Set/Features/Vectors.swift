import Foundation

typealias Vector = [Float]

protocol FeatureVector {
  associatedtype T
  var featureType: FeatureType<T> { get }
  func encode() -> Vector
}

class AnyFeatureVector<U>: FeatureVector {
  typealias T = U
  let featureType: FeatureType<U>

  let _encode: () -> Vector

  init<Base: FeatureVector>(base: Base) where Base.T == U {
    _encode = base.encode
    featureType = base.featureType
  }

  func encode() -> Vector {
    return _encode()
  }
}

class FeatureVectorType<T> {
  var featureVector: AnyFeatureVector<T>

  init(featureVector: AnyFeatureVector<T>) {
    self.featureVector = featureVector
  }

  func encode() -> Vector {
    return featureVector.encode()
  }
}

extension StateFeatures {

  class IntFeatureVector: FeatureVector {
    typealias T = Int
    let featureType: FeatureType<T>

    init(featureType: FeatureType<T>) {
      self.featureType = featureType
    }

    func encode() -> Vector {
      guard let value = featureType.feature.value else {
        return []
      }
      return [Float(value)]
    }
  }

  class DoublesFeatureVector: FeatureVector {
    typealias T = [Double]
    let featureType: FeatureType<T>

    init(featureType: FeatureType<T>) {
      self.featureType = featureType
    }

    func encode() -> Vector {
      guard let value = featureType.feature.value else {
        return []
      }
      return value.map { Float($0) }
    }
  }

  class DateFeatureVector: FeatureVector {
    typealias T = Date
    let featureType: FeatureType<T>

    init(featureType: FeatureType<T>) {
      self.featureType = featureType
    }

    func encode() -> [Float] {
      guard let value = featureType.feature.value else {
        return []
      }
      return value.encode().map { Float($0) }
    }
  }

}
