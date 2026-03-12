import Foundation
import CloudKit

class iCloudManager {
    static let shared = iCloudManager()

    private let container = CKContainer.default()
    private let database = CKContainer.default().publicCloudDatabase

    private init() {}

    func saveCardToiCloud(_ card: Card, imageData: Data, completion: @escaping (Result<Void, Error>) -> Void) {
        let cardRecord = CKRecord(recordType: "Card")
        cardRecord["name"] = card.name
        cardRecord["imageUrl"] = card.imageUrl ?? ""
        cardRecord["createdAt"] = card.createdAt

        let imageDataAsset = CKAsset(fileURL: generateFileURL(for: imageData))

        cardRecord["image"] = imageDataAsset

        database.save(cardRecord) { [weak self] (record, error) in
            if let error = error {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
                return
            }

            DispatchQueue.main.async {
                card.isSynced = true
                try? self?.context.save()
                completion(.success(()))
            }
        }
    }

    func fetchCardsFromiCloud(completion: @escaping (Result<[Card], Error>) -> Void) {
        let query = CKQuery(recordType: "Card", predicate: NSPredicate(format: "TRUEPREDICATE"))

        database.perform(query, inZoneWith: nil) { [weak self] (records, error) in
            if let error = error {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
                return
            }

            guard let self = self, let records = records else {
                DispatchQueue.main.async {
                    completion(.success([]))
                }
                return
            }

            var fetchedCards: [Card] = []

            for record in records {
                let card = Card.create(in: self.context)
                card.name = record["name"] as? String ?? ""
                card.imageUrl = record["imageUrl"] as? String
                card.createdAt = record["createdAt"] as? Date ?? Date()
                card.isSynced = true
                card.id = UUID(uuidString: record.recordID.recordName) ?? UUID()

                fetchedCards.append(card)
            }

            do {
                try self.context.save()
                DispatchQueue.main.async {
                    completion(.success(fetchedCards))
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(error))
                }
            }
        }
    }

    private func generateFileURL(for data: Data) -> URL {
        let tempDir = FileManager.default.temporaryDirectory
        let fileName = UUID().uuidString + ".png"
        let fileURL = tempDir.appendingPathComponent(fileName)

        do {
            try data.write(to: fileURL)
        } catch {
            print("Failed to write data to file: \(error)")
        }

        return fileURL
    }
}