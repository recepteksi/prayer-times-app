import Flutter
import Network
import UIKit

/// The iPhone/iPad side of the `prayer_tv/platform` channel (Android: MainActivity.kt).
/// iOS has no auto-start, home mode, TV settings or self-update, so it answers only:
/// `filesDir`, `isOnline`, `status`, `setTexts`, `setKeepScreenOn`, `openStore` and
/// `takeLink` (a TV's pairing link kept by SceneDelegate, given once) and `scanCode`
/// (the app's own camera screen for a TV's QR, QrScannerController).
/// Every other call is "not implemented", which the Dart side turns into its fallback.
/// Updates come from the App Store only: the Dart side looks the newest version up
/// (UpdateService) and `openStore` opens the app's App Store page.
@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private static let keepScreenOnKey = "keepScreenOn"
  private let pathMonitor = NWPathMonitor()
  private var online = true
  private static var pendingLink: String?

  static func keep(_ url: URL) {
    if url.scheme == "prayertimes" && url.host == "pair" { pendingLink = url.absoluteString }
  }

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    pathMonitor.pathUpdateHandler = { [weak self] path in
      self?.online = path.status == .satisfied
    }
    pathMonitor.start(queue: DispatchQueue(label: "prayer_tv.network"))
    applyKeepScreenOn()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    guard let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "PrayerTvPlatform") else {
      return
    }
    FlutterMethodChannel(name: "prayer_tv/platform", binaryMessenger: registrar.messenger())
      .setMethodCallHandler { [weak self] call, result in
        self?.handle(call, result)
      }
  }

  private func handle(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    switch call.method {
    case "filesDir":
      result(filesDir())
    case "isOnline":
      result(online)
    case "takeLink":
      result(Self.pendingLink)
      Self.pendingLink = nil
    case "scanCode":
      QrScannerController.present(over: topController()) { found, text in
        result(["result": found, "text": text as Any])
      }
    case "status":
      result(status())
    case "setTexts":
      result(nil)  // Android notification texts; nothing to show on iOS.
    case "setKeepScreenOn":
      UserDefaults.standard.set(call.arguments as? Bool ?? true, forKey: Self.keepScreenOnKey)
      applyKeepScreenOn()
      result(nil)
    case "openStore":
      let url = (call.arguments as? [String: Any])?["url"] as? String
      guard let link = url.flatMap(URL.init(string:)) else {
        result(false)
        return
      }
      UIApplication.shared.open(link) { opened in result(opened) }
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  /// The screen in front, to show the camera over it.
  private func topController() -> UIViewController? {
    let window = UIApplication.shared.connectedScenes
      .compactMap { ($0 as? UIWindowScene)?.keyWindow }
      .first
    var top = window?.rootViewController
    while let shown = top?.presentedViewController { top = shown }
    return top
  }

  /// Application Support: kept across launches, backed up, never shown in the Files app.
  private func filesDir() -> String? {
    let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
    guard let dir else { return nil }
    try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
    return dir.path
  }

  private func keepScreenOn() -> Bool {
    UserDefaults.standard.object(forKey: Self.keepScreenOnKey) as? Bool ?? true
  }

  private func applyKeepScreenOn() {
    let on = keepScreenOn()
    DispatchQueue.main.async { UIApplication.shared.isIdleTimerDisabled = on }
  }

  private func status() -> [String: Any] {
    let info = Bundle.main.infoDictionary ?? [:]
    return [
      "autoStart": false,
      "canOpen": true,
      "homeMode": false,
      "keepScreenOn": keepScreenOn(),
      "tvSleepMs": 0,
      "version": info["CFBundleShortVersionString"] as? String ?? "",
      "tv": false,
      "canLocate": false,
      "selfUpdate": false,
      "canInstall": false,
      "store": "apple",
      "appId": Bundle.main.bundleIdentifier ?? "",
    ]
  }
}
