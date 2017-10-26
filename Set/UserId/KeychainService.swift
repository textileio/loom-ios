import Foundation
import Security

// Constant Identifiers
let userAccount = "AuthenticatedUser"

/**
 *  User defined keys for new entry
 *  Note: add new keys for new secure item and use them in load and save methods
 */

let userIdKey = "KeyForUserId"

// Arguments for the keychain queries
let kSecClassValue = NSString(format: kSecClass)
let kSecAttrAccountValue = NSString(format: kSecAttrAccount)
let kSecValueDataValue = NSString(format: kSecValueData)
let kSecClassGenericPasswordValue = NSString(format: kSecClassGenericPassword)
let kSecAttrServiceValue = NSString(format: kSecAttrService)
let kSecMatchLimitValue = NSString(format: kSecMatchLimit)
let kSecReturnDataValue = NSString(format: kSecReturnData)
let kSecMatchLimitOneValue = NSString(format: kSecMatchLimitOne)

internal class KeychainService {

  /**
   * Exposed methods to perform save and load queries.
   */

  public class func saveUserId(token: String) {
    self.save(service: userIdKey, data: token)
  }

  public class func loadUserId() -> String? {
    return self.load(service: userIdKey)
  }

  /**
   * Internal methods for querying the keychain.
   */

  private class func save(service: String, data: String) {
    let dataFromString: Data = data.data(using: .utf8, allowLossyConversion: false)!

    // Instantiate a new default keychain query
    let keychainQuery: NSMutableDictionary = NSMutableDictionary(objects: [kSecClassGenericPasswordValue, service, userAccount, dataFromString], forKeys: [kSecClassValue, kSecAttrServiceValue, kSecAttrAccountValue, kSecValueDataValue])

    // Delete any existing items
    SecItemDelete(keychainQuery as CFDictionary)

    // Add the new keychain item
    SecItemAdd(keychainQuery as CFDictionary, nil)
  }

  private class func load(service: String) -> String? {
    // Instantiate a new default keychain query
    // Tell the query to return a result
    // Limit our results to one item
    let keychainQuery: NSMutableDictionary = NSMutableDictionary(objects: [kSecClassGenericPasswordValue, service, userAccount, kCFBooleanTrue, kSecMatchLimitOneValue], forKeys: [kSecClassValue, kSecAttrServiceValue, kSecAttrAccountValue, kSecReturnDataValue, kSecMatchLimitValue])

    var dataTypeRef :AnyObject?

    // Search for the keychain items
    let status: OSStatus = SecItemCopyMatching(keychainQuery, &dataTypeRef)
    var contentsOfKeychain: String? = nil

    if status == errSecSuccess {
      if let retrievedData = dataTypeRef as? Data {
        contentsOfKeychain = String(data: retrievedData, encoding: .utf8)
      }
    } else {
      print("Nothing was retrieved from the keychain. Status code \(status)")
    }

    return contentsOfKeychain
  }
}
