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

  init(scope: String? = nil) throws {
    self.scope = scope
    try fileManager.createDirectory(at: try getDirectoryUrl(scope: scope), withIntermediateDirectories: true, attributes: nil)
  }

  func store<T, U>(object: T?, withKey key: U) throws where T: Swift.Encodable, U: RawRepresentable, U.RawValue == String {
    try deleteData(forKey: key)
    guard let object = object else { return }
    let archiver = NSKeyedArchiver()
    try archiver.encodeEncodable(object, forKey: key.rawValue)
    archiver.finishEncoding()
    try write(data: archiver.encodedData, forKey: key)
  }

  func retrieveObject<T, U>(forKey key: U) -> T? where T: Decodable, U: RawRepresentable, U.RawValue == String {
    let d: Data
    do {
      d = try data(forKey: key)
    } catch {
      return nil
    }
    let unarchiver = NSKeyedUnarchiver(forReadingWith: d)
    return unarchiver.decodeDecodable(T.self, forKey: key.rawValue)
  }

  func deleteObject<U>(withKey key: U) throws where U: RawRepresentable, U.RawValue == String {
    try deleteData(forKey: key)
  }

  // MARK: Private

  private let fileManager = FileManager.default
  private let scope: String?

  private func data<U>(forKey key: U) throws -> Data where U: RawRepresentable, U.RawValue == String {
    return try Data(contentsOf: try getUrl(forKey: key))
  }

  private func write<U>(data: Data, forKey key: U) throws where U: RawRepresentable, U.RawValue == String {
    let url = try getUrl(forKey: key)
    if !fileManager.fileExists(atPath: url.path) {
      fileManager.createFile(atPath: url.path, contents: nil, attributes: nil)
    }
    try data.write(to: url)
  }

  private func deleteData<U>(forKey key: U) throws where U: RawRepresentable, U.RawValue == String {
    let url = try getUrl(forKey: key)
    let fileManager = FileManager()
    if fileManager.fileExists(atPath: url.path) {
      try FileManager().removeItem(at: url)
    }
  }

  private func getUrl<U>(forKey key: U) throws -> URL where U: RawRepresentable, U.RawValue == String {
    return try getDirectoryUrl(scope: scope).appendingPathComponent(key.rawValue)
  }

  private func getDirectoryUrl(scope: String?) throws -> URL {
    var url = try fileManager
      .url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
      .appendingPathComponent("Storage", isDirectory: true)
    if let scope = scope {
      url.appendPathComponent(scope, isDirectory: true)
    }
    return url
  }
}

