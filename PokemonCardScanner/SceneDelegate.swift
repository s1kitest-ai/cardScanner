import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = (scene as? UIWindowScene) else { return }

        window = UIWindow(windowScene: windowScene)
        let viewController = CardListViewController()
        window?.rootViewController = UINavigationController(rootViewController: viewController)
        window?.makeKeyAndVisible()
    }

    func sceneDidDisconnect(_ scene: UIScene) {
        // Clean up any resources
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        // Reactivate the app
    }

    func sceneWillResignActive(_ scene: UIScene) {
        // Go to background
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        // Enter foreground
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        // Handle background transition
    }
}