//
//  SceneDelegate.swift
//  SmartNumbers
//
//  Scene lifecycle management and window orchestration
//

import AppTrackingTransparency
import UIKit

/// Scene delegate coordinating window presentation and state persistence
final class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    // MARK: - Window Context Container

    private struct WindowContext {
        var primaryWindow: UIWindow?
        let trackingRequestDelay: TimeInterval

        init() {
            self.primaryWindow = nil
            self.trackingRequestDelay = 2.0
        }
    }

    // MARK: - Appearance Configuration Container

    private struct AppearanceConfiguration {
        let modernSystemVersion: Float

        static var standard: AppearanceConfiguration {
            AppearanceConfiguration(modernSystemVersion: 15.0)
        }
    }

    // MARK: - Properties

    private var windowContext = WindowContext()
    private let appearanceConfig = AppearanceConfiguration.standard

    var window: UIWindow? {
        get { windowContext.primaryWindow }
        set { windowContext.primaryWindow = newValue }
    }

    // MARK: - Scene Connection

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }

        establishWindowHierarchy(in: windowScene)
        applyGlobalVisualConfiguration()
    }

    // MARK: - Scene Lifecycle Transitions

    func sceneDidDisconnect(_ scene: UIScene) {
        performDisconnectionCleanup()
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        scheduleTrackingAuthorizationRequest()
    }

    func sceneWillResignActive(_ scene: UIScene) {
        preserveActiveGameSession()
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        prepareForForegroundTransition()
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        preserveActiveGameSession()
    }

    // MARK: - Window Establishment

    private func establishWindowHierarchy(in windowScene: UIWindowScene) {
        let applicationWindow = UIWindow(windowScene: windowScene)
        let rootController = TerracottaHomeViewController()

        applicationWindow.rootViewController = rootController
        windowContext.primaryWindow = applicationWindow
        applicationWindow.makeKeyAndVisible()
    }

    // MARK: - Appearance Configuration

    private func applyGlobalVisualConfiguration() {
        guard #available(iOS 15.0, *) else { return }
        // Reserved for iOS 15+ specific visual customizations
    }

    // MARK: - Tracking Authorization

    private func scheduleTrackingAuthorizationRequest() {
        let dispatchTime = DispatchTime.now() + windowContext.trackingRequestDelay

        DispatchQueue.main.asyncAfter(deadline: dispatchTime) {
            ATTrackingManager.requestTrackingAuthorization { _ in }
        }
    }

    // MARK: - State Preservation

    private func preserveActiveGameSession() {
        guard let rootController = windowContext.primaryWindow?.rootViewController else { return }
        traverseAndPreserveGameState(from: rootController)
    }

    private func traverseAndPreserveGameState(from controller: UIViewController) {
        if controller is CrystalGameViewController {
            // Game controller manages its own state persistence
            return
        }

        if let presentedController = controller.presentedViewController {
            traverseAndPreserveGameState(from: presentedController)
        }

        controller.children.forEach { childController in
            traverseAndPreserveGameState(from: childController)
        }
    }

    // MARK: - Lifecycle Helpers

    private func performDisconnectionCleanup() {
        // Reserved for scene disconnection resource cleanup
    }

    private func prepareForForegroundTransition() {
        // Reserved for foreground transition preparations
    }
}
