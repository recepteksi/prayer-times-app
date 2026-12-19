import Flutter
import UIKit

/// Keeps a TV's pairing link (prayertimes://pair/…) for the Dart side's
/// `takeLink`, whether it opened the app or arrived while it ran.
class SceneDelegate: FlutterSceneDelegate {
  override func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions
  ) {
    super.scene(scene, willConnectTo: session, options: connectionOptions)
    connectionOptions.urlContexts.first.map { AppDelegate.keep($0.url) }
  }

  override func scene(_ scene: UIScene, openURLContexts URLContexts: Set<UIOpenURLContext>) {
    super.scene(scene, openURLContexts: URLContexts)
    URLContexts.first.map { AppDelegate.keep($0.url) }
  }
}
