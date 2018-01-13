import Foundation

internal struct TextLog: TextOutputStream {

  static var log: TextLog = TextLog()

  private init() {}

  /// Appends the given string to the stream.
  mutating func write(_ string: String) {
    let paths = FileManager.default.urls(for: .documentDirectory, in: .allDomainsMask)
    let documentDirectoryPath = paths.first!
    let log = documentDirectoryPath.appendingPathComponent("LoomLog.txt")

    do {
      let handle = try FileHandle(forWritingTo: log)
      handle.seekToEndOfFile()
      handle.write(string.data(using: .utf8)!)
      handle.closeFile()
    } catch {
      print(error.localizedDescription)
      do {
        try string.data(using: .utf8)?.write(to: log)
      } catch {
        print(error.localizedDescription)
      }
    }

  }

}
