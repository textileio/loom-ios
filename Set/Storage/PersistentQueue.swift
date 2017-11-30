import Foundation
import CoreData

class PersistentQueue<Item: Codable> {

  enum Completion {
    case clear
    case reEnqueue
  }

  typealias FinishWithCompletion = (Completion) -> Void

  private enum ItemState: String {
    case pending
    case processing
  }

  private let container: NSPersistentContainer
  private var backgroundContext: NSManagedObjectContext?

  init(scope: String? = nil, name: String, completion: @escaping (PersistentQueue<Item>, Error?) -> Void) {
    let bundle = Bundle(identifier: "gl.set.Set")
      ?? Bundle(identifier: "com.set.app")
      ?? Bundle(identifier: "com.set.app-staging")
      ?? Bundle(identifier: "com.set.app-development")
      ?? Bundle(for: PersistentQueue.self)
    let url = bundle.url(forResource: "PersistentQueue", withExtension: "momd")!
    let model = NSManagedObjectModel(contentsOf: url)!
    container = NSPersistentContainer(name: name, managedObjectModel: model)

    let fileManager = FileManager.default

    var storeUrl = try! fileManager
      .url(for: .documentDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
      .appendingPathComponent("PersistentQueues", isDirectory: true)
    if let scope = scope {
      storeUrl.appendPathComponent(scope, isDirectory: true)
    }
    try! fileManager.createDirectory(at: storeUrl, withIntermediateDirectories: true, attributes: nil)

    storeUrl.appendPathComponent(name + ".sqlite")
    let description = NSPersistentStoreDescription(url: storeUrl)
    container.persistentStoreDescriptions = [description]

    container.loadPersistentStores { [unowned self] _, error in
      self.backgroundContext = self.container.newBackgroundContext()
      completion(self, error)
    }
  }

  /**
   Asynchronously enqueue an Item.
   - Important: All work is done on a background thread!

   - Parameters:
   - item: Item to be pushed.
   */
  internal func enqueue(item: Item) {
    let date = Date()
    backgroundContext?.perform { [weak self] in
      guard let context = self?.backgroundContext else {
        return
      }
      do {
        let encoder = JSONEncoder()
        let data = try encoder.encode(item)
        guard data.count > 0 else {
          return
        }
        guard let item = NSEntityDescription.insertNewObject(forEntityName: "PersistentQueueItem", into: context) as? PersistentQueueItem else {
          return
        }
        item.id = UUID().uuidString
        item.timestamp = date
        item.data = data
        item.status = ItemState.pending.rawValue
        try context.save()
        try self?.container.viewContext.save()
      } catch {
        print(error)
      }
    }
  }

  /**
   Asynchronously enqueue many Items.
   - Important: All work is done on a background thread!

   - Parameters:
   - items: Items to be pushed.
   */
  internal func enqueue<T: Sequence>(items: T) where T.Element == Item {
    items.forEach { enqueue(item: $0) }
  }

  /**
   Asynchronously dequeue item.
   - Important: All work is done and the completion closure is called on a background thread!

   - Parameters:
   - completion: Closure to call with retrieved item and a closure that must be called when done processing the item.
   */
  internal func dequeue(completion: @escaping (Item?, @escaping FinishWithCompletion) -> Void) {
    dequeue(limit: 1) { (items, finish) in
      let item = items.first
      completion(item, finish)
    }
  }

  /**
   Asynchronously dequeue all items.
   - Important: All work is done and the completion closure is called on a background thread!

   - Parameters:
   - completion: Closure to call with retrieved items and a closure that must be called when done processing the items.
   */
  internal func dequeueAll(completion: @escaping ([Item], @escaping FinishWithCompletion) -> Void) {
    dequeue(limit: 0, completion: completion)
  }

  /**
   Asynchronously dequeue limit number of items.
   - Important: All work is done and the completion closure is called on a background thread!

   - Parameters:
   - limit: The maximum number of items to retrieve.
   - completion: Closure to call with retrieved items and a closure that must be called when done processing the items.
   */
  internal func dequeue(limit: Int, completion: @escaping ([Item], @escaping FinishWithCompletion) -> Void) {
    backgroundContext?.perform { [weak self] in
      guard let context = self?.backgroundContext else {
        return
      }
      let predicate = NSPredicate(format: "status = %@", ItemState.pending.rawValue)
      let sort = NSSortDescriptor(key: "timestamp", ascending: true)
      let fetch = NSFetchRequest<PersistentQueueItem>(entityName: "PersistentQueueItem")
      fetch.predicate = predicate
      if limit > 0 {
        fetch.fetchLimit = limit
      }
      fetch.sortDescriptors = [sort]
      guard let results = try? context.fetch(fetch) else {
        let finish: FinishWithCompletion = { _ in }
        completion([], finish)
        return
      }
      let items = results
        .flatMap { $0.data }
        .flatMap { data -> Item? in
          let decoder = JSONDecoder()
          return try? decoder.decode(Item.self, from: data)
        }
      results.forEach { $0.status = ItemState.processing.rawValue }
      try? context.save()
      try? self?.container.viewContext.save()

      let finish: FinishWithCompletion = { status in
        switch status {
        case .clear:
          results.forEach { context.delete($0) }
        case .reEnqueue:
          results.forEach { $0.status = ItemState.pending.rawValue }
        }
        try? context.save()
        try? self?.container.viewContext.save()
      }

      completion(items, finish)
    }
  }

  /**
   Asynchronously clear all items, deleting their backing objects from the store.
   - Important: All work is done and the completion closure is called on a background thread!

   - Parameters:
   - completion: Closure to call once stored data is cleared.
   */
  internal func clear(completion: @escaping () -> Void) {
    dequeueAll { _, finish in
      finish(.clear)
      completion()
    }
  }

}
