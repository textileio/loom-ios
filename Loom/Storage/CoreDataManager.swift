import Foundation
import CoreData

class CoreDataManager {
  private let scope: String?
  private let storeName: String
  private let modelName: String

  private lazy var managedObjectModel: NSManagedObjectModel? = {
    let bundle = Bundle(identifier: "io.textile.loom")
      ?? Bundle(identifier: "com.set.app")
      ?? Bundle(identifier: "com.set.app-staging")
      ?? Bundle(identifier: "com.set.app-development")
      ?? Bundle(for: CoreDataManager.self)
    guard let url = bundle.url(forResource: self.modelName, withExtension: "momd") else {
      return nil
    }
    let model = NSManagedObjectModel(contentsOf: url)
    return model
  }()

  private lazy var persistentStoreCoordinator: NSPersistentStoreCoordinator? = {
    guard let managedObjectModel = self.managedObjectModel else {
      return nil
    }
    let persistentStoreURL = self.persistentStoreURL
    let persistentStoreCoordinator = NSPersistentStoreCoordinator(managedObjectModel: managedObjectModel)
    do {
      let options = [
        NSMigratePersistentStoresAutomaticallyOption: true,
        NSInferMappingModelAutomaticallyOption: true
      ]
      try persistentStoreCoordinator.addPersistentStore(ofType: NSSQLiteStoreType, configurationName: nil, at: persistentStoreURL, options: options)
    } catch {
      let addPersistentStoreError = error as NSError
      print("Unable to Add Persistent Store")
      print("\(addPersistentStoreError.localizedDescription)")
    }
    return persistentStoreCoordinator
  }()

  private var persistentStoreURL: URL {
    let fileName = "\(storeName).sqlite"
    let fileManager = FileManager.default
    var storeUrl = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
      .appendingPathComponent(modelName, isDirectory: true)
    if let scope = scope {
      storeUrl.appendPathComponent(scope, isDirectory: true)
    }
    try! fileManager.createDirectory(at: storeUrl, withIntermediateDirectories: true, attributes: nil)
    storeUrl.appendPathComponent(fileName)
    return storeUrl
  }

  private lazy var privateManagedObjectContext: NSManagedObjectContext = {
    let managedObjectContext = NSManagedObjectContext(concurrencyType: .privateQueueConcurrencyType)
    managedObjectContext.persistentStoreCoordinator = self.persistentStoreCoordinator
    return managedObjectContext
  }()

  public private(set) lazy var managedObjectContext: NSManagedObjectContext = {
    let managedObjectContext = NSManagedObjectContext(concurrencyType: .mainQueueConcurrencyType)
    managedObjectContext.parent = self.privateManagedObjectContext
    return managedObjectContext
  }()

  init(scope: String? = nil, storeName: String? = nil, modelName: String) {
    self.scope = scope
    self.storeName = storeName ?? modelName
    self.modelName = modelName
  }

  internal func saveChanges() {
    managedObjectContext.performAndWait {
      do {
        if self.managedObjectContext.hasChanges {
          try self.managedObjectContext.save()
        }
      } catch {
        let saveError = error as NSError
        print("Unable to Save Changes of Main Managed Object Context")
        print("\(saveError), \(saveError.localizedDescription)")
      }
    }
    privateManagedObjectContext.perform {
      do {
        if self.privateManagedObjectContext.hasChanges {
          try self.privateManagedObjectContext.save()
        }
      } catch {
        let saveError = error as NSError
        print("Unable to Save Changes of Private Managed Object Context")
        print("\(saveError), \(saveError.localizedDescription)")
      }
    }
  }
}
