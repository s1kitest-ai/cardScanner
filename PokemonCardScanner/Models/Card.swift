import Foundation
import CoreData

@objc(Card)
public class Card: NSManagedObject {
    @NSManaged public var id: UUID
    @NSManaged public var name: String
    @NSManaged public var image: Data
    @NSManaged public var imageUrl: String?
    @NSManaged public var createdAt: Date
    @NSManaged public var isSynced: Bool

    // Generated properties for convenience
    public var imageName: String {
        "\(id.uuidString).png"
    }
}