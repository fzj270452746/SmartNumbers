
import AppTrackingTransparency
import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = (scene as? UIWindowScene) else { return }

        // Create window
        let window = UIWindow(windowScene: windowScene)

        // Set the home view controller as root
        let homeViewController = TerracottaHomeViewController()
        window.rootViewController = homeViewController

        // Configure window
        self.window = window
        window.makeKeyAndVisible()

        // Apply global appearance
        configureGlobalAppearance()
    }

    func sceneDidDisconnect(_ scene: UIScene) {
        // Called as the scene is being released by the system.
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            ATTrackingManager.requestTrackingAuthorization {_ in }
        }
    }

    func sceneWillResignActive(_ scene: UIScene) {
        // Called when the scene will move from an active state to an inactive state.
        // Save any ongoing endless game
        saveEndlessGameIfNeeded()
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        // Called as the scene transitions from the background to the foreground.
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        // Called as the scene transitions from the foreground to the background.
        // Save any ongoing endless game
        saveEndlessGameIfNeeded()
    }

    // MARK: - Private Helpers

    private func configureGlobalAppearance() {
        // Configure status bar appearance if needed
        if #available(iOS 15.0, *) {
            // iOS 15+ specific configurations
        }
    }

    private func saveEndlessGameIfNeeded() {
        // Find the active game controller and save state if in endless mode
        if let rootVC = window?.rootViewController {
            findAndSaveGameState(in: rootVC)
        }
    }

    private func findAndSaveGameState(in viewController: UIViewController) {
        // Check if this is the game view controller
        if let gameVC = viewController as? CrystalGameViewController {
            // The game controller handles saving in viewWillDisappear
            return
        }

        // Check presented view controller
        if let presentedVC = viewController.presentedViewController {
            findAndSaveGameState(in: presentedVC)
        }

        // Check child view controllers
        for childVC in viewController.children {
            findAndSaveGameState(in: childVC)
        }
    }
}
