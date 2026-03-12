import Foundation
import CoreData

@objc(Card)
public class Card: NSManagedObject {
}

extension Card {
    static func fetchRequest() -> NSFetchRequest<Card> {
        return NSFetchRequest<Card>(entityName: "Card")
    }

    static func create(in context: NSManagedObjectContext) -> Card {
        let card = Card(context: context)
        card.id = UUID()
        card.createdAt = Date()
        card.isSynced = false
        return card
    }
}