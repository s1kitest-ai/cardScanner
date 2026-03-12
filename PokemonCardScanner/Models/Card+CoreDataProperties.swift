import Foundation
import CoreData

extension Card {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<Card> {
        return NSFetchRequest<Card>(entityName: "Card")
    }

    @NSManaged public var id: UUID
    @NSManaged public var name: String
    @NSManaged public var image: Data
    @NSManaged public var imageUrl: String?
    @NSManaged public var createdAt: Date
    @NSManaged public var isSynced: Bool
}