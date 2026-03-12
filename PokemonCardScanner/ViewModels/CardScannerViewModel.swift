import Foundation
import CoreData

class CardScannerViewModel: NSObject, ObservableObject {
    @Published var cards: [Card] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let context: NSManagedObjectContext

    override init() {
        self.context = CardScannerApp.shared.persistentContainer.viewContext
        super.init()
        fetchCards()
    }

    func fetchCards() {
        isLoading = true
        errorMessage = nil

        let fetchRequest: NSFetchRequest<Card> = Card.fetchRequest()
        fetchRequest.sortDescriptors = [NSSortDescriptor(keyPath: \Card.createdAt, ascending: false)]

        do {
            cards = try context.fetch(fetchRequest)
            isLoading = false
        } catch {
            errorMessage = error.localizedDescription
            isLoading = false
        }
    }

    func addCard(name: String, imageData: Data, imageUrl: String?) {
        let card = Card.create(in: context)
        card.name = name
        card.image = imageData
        card.imageUrl = imageUrl
        card.isSynced = false

        do {
            try context.save()
            fetchCards()
        } catch {
            errorMessage = "Failed to save card: \(error.localizedDescription)"
        }
    }

    func deleteCard(at indexSet: IndexSet) {
        let cardsToDelete = cards[indexSet]

        for card in cardsToDelete {
            context.delete(card)
        }

        do {
            try context.save()
            fetchCards()
        } catch {
            errorMessage = "Failed to delete card: \(error.localizedDescription)"
        }
    }

    func syncToiCloud() {
        // Mark all unsynced cards as synced
        for card in cards where !card.isSynced {
            card.isSynced = true
        }

        do {
            try context.save()
            fetchCards()
        } catch {
            errorMessage = "Failed to sync to iCloud: \(error.localizedDescription)"
        }
    }
}