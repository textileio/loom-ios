import Foundation

extension String: RawRepresentable {
  public typealias RawValue = String

  public var rawValue: String {
    return self
  }

  public init?(rawValue: String) {
    self.init(rawValue)
  }
}

class Storage {

  // MARK: Public

  init(scope: String? = nil) {
    self.scope = scope
    if let url = directoryUrl {
      try? fileManager.createDirectory(at: url, withIntermediateDirectories: true, attributes: nil)
    }
  }

  func store<T, U>(object: T?, withKey key: U) where T: Swift.Encodable, U: RawRepresentable, U.RawValue == String {
    deleteData(forKey: key)
    guard let object = object else { return }
    let archiver = NSKeyedArchiver()
    try? archiver.encodeEncodable(object, forKey: key.rawValue)
    archiver.finishEncoding()
    write(data: archiver.encodedData, forKey: key)
  }

  func retrieveObject<T, U>(forKey key: U) -> T? where T: Decodable, U: RawRepresentable, U.RawValue == String {
    guard let d = data(forKey: key) else {
      return nil
    }
    let unarchiver = NSKeyedUnarchiver(forReadingWith: d)
    return unarchiver.decodeDecodable(T.self, forKey: key.rawValue)
  }

  func deleteObject<U>(withKey key: U) where U: RawRepresentable, U.RawValue == String {
    deleteData(forKey: key)
  }

  // MARK: Private

  private let fileManager = FileManager.default
  private let scope: String?

  private var directoryUrl: URL? {
    var url = try? fileManager
      .url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
      .appendingPathComponent("Storage", isDirectory: true)
    if let scope = scope {
      url?.appendPathComponent(scope, isDirectory: true)
    }
    return url
  }

  private func data<U>(forKey key: U) -> Data? where U: RawRepresentable, U.RawValue == String {
    guard let url = getUrl(forKey: key) else {
      return nil
    }
    return try? Data(contentsOf: url)
  }

  private func write<U>(data: Data, forKey key: U) where U: RawRepresentable, U.RawValue == String {
    guard let url = getUrl(forKey: key) else {
      return
    }
    if !fileManager.fileExists(atPath: url.path) {
      fileManager.createFile(atPath: url.path, contents: nil, attributes: nil)
    }
    try? data.write(to: url)
  }

  private func deleteData<U>(forKey key: U) where U: RawRepresentable, U.RawValue == String {
    guard let url = getUrl(forKey: key),
          fileManager.fileExists(atPath: url.path)
      else {
        return
      }
    try? fileManager.removeItem(at: url)
  }

  private func getUrl<U>(forKey key: U) -> URL? where U: RawRepresentable, U.RawValue == String {
    return directoryUrl?.appendingPathComponent(key.rawValue)
  }
}

