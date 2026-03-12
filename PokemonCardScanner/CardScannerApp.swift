import UIKit

@main
class CardScannerApp: UIApplication {
    var persistentContainer: NSPersistentContainer {
        return (UIApplication.shared.delegate as! AppDelegate).persistentContainer
    }

    static let shared = CardScannerApp()
}