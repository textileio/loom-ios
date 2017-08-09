import Foundation
import UIKit
import UserNotifications

/* ClientEventIdentifier 
  is an alias of String adding the features for cleaning up a string 
  as an eventId for storage, retreival etc. 
*/
public typealias ClientEventName = String
extension ClientEventName {
  var id: String {
    return sanitizeString(self.lowercased())
  }
  // TODO: If we ask users to type their events into the Server-side dialog as well, we need to match this sanitization
  func sanitizeString(_ text: String) -> String {
    let targetCharacters : Set<Character> =
      Set("abcdefghijklmnopqrstuvwxyz1234567890_".characters)
    return String(
      text.characters.map { targetCharacters.contains($0) ? $0 : "_" }
    )
  }
}

public extension SetSDK {

  public static func track(event: ClientEventName, date: Date = Date()) {
    SetSDK.instance.customEventsSketch.add(event: event, date: date)
  }
  
}
