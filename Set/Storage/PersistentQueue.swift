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

  private let coreDataManager: CoreDataManager

  init(scope: String? = nil, name: String) {
    coreDataManager = CoreDataManager(scope: scope, storeName: name, modelName: "PersistentQueue")
  }

  /**
   Asynchronously enqueue an Item.
   - Important: All work is done on a background thread!

   - Parameters:
   - item: Item to be pushed.
   */
  internal func enqueue(item: Item) {
    do {
      let encoder = JSONEncoder()
      let data = try encoder.encode(item)
      guard data.count > 0 else {
        return
      }
      guard let item = NSEntityDescription.insertNewObject(forEntityName: "PersistentQueueItem", into: coreDataManager.managedObjectContext) as? PersistentQueueItem else {
        return
      }
      item.id = UUID().uuidString
      item.timestamp = Date()
      item.data = data
      item.status = ItemState.pending.rawValue
      coreDataManager.saveChanges()
    } catch {
      print(error)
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
  internal func dequeue() -> (Item?, FinishWithCompletion) {
    let results = dequeue(limit: 1)
    return (results.0.first, results.1)
  }

  /**
   Asynchronously dequeue all items.
   - Important: All work is done and the completion closure is called on a background thread!

   - Parameters:
   - completion: Closure to call with retrieved items and a closure that must be called when done processing the items.
   */
  internal func dequeueAll() -> ([Item], FinishWithCompletion) {
    let results = dequeue(limit: 0)
    return results
  }

  /**
   Asynchronously dequeue limit number of items.
   - Important: All work is done and the completion closure is called on a background thread!

   - Parameters:
   - limit: The maximum number of items to retrieve.
   - completion: Closure to call with retrieved items and a closure that must be called when done processing the items.
   */
  internal func dequeue(limit: Int) -> ([Item], FinishWithCompletion) {
    let context = coreDataManager.managedObjectContext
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
      return ([], finish)
    }
    let items = results
      .flatMap { $0.data }
      .flatMap { data -> Item? in
        let decoder = JSONDecoder()
        return try? decoder.decode(Item.self, from: data)
    }
    results.forEach { $0.status = ItemState.processing.rawValue }
    try? context.save()

    let finish: FinishWithCompletion = { status in
      switch status {
      case .clear:
        results.forEach { context.delete($0) }
      case .reEnqueue:
        results.forEach { $0.status = ItemState.pending.rawValue }
      }
      try? context.save()
    }
    return (items, finish)
  }

  /**
   Asynchronously clear all items, deleting their backing objects from the store.
   - Important: All work is done and the completion closure is called on a background thread!

   - Parameters:
   - completion: Closure to call once stored data is cleared.
   */
  internal func clear() {
    let results = dequeueAll()
    results.1(.clear)
  }

}
