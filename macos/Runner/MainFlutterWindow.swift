import Cocoa
import FlutterMacOS
import Network

/// The Mac side of the `prayer_tv/platform` channel (Android: MainActivity.kt, iOS:
/// AppDelegate.swift). A Mac has no auto-start, home mode, TV settings or self-update, so it
/// answers only `filesDir`, `isOnline`, `status`, `setTexts`, `setKeepScreenOn` and
/// `openStore`; every other call is "not implemented" and the Dart side uses its fallback.
/// "Keep the screen on" holds a display-sleep assertion while the window is open. Updates come
/// from the Mac App Store (Dart looks the version up; `openStore` opens the page).
class MainFlutterWindow: NSWindow {
  private static let keepScreenOnKey = "keepScreenOn"
  private let pathMonitor = NWPathMonitor()
  private var online = true
  private var awake: NSObjectProtocol?

  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)
    self.title = "Namaz Vakti"

    RegisterGeneratedPlugins(registry: flutterViewController)

    pathMonitor.pathUpdateHandler = { [weak self] path in
      self?.online = path.status == .satisfied
    }
    pathMonitor.start(queue: DispatchQueue(label: "prayer_tv.network"))
    applyKeepScreenOn()

    FlutterMethodChannel(
      name: "prayer_tv/platform",
      binaryMessenger: flutterViewController.engine.binaryMessenger
    ).setMethodCallHandler { [weak self] call, result in
      self?.handle(call, result)
    }

    super.awakeFromNib()
  }

  private func handle(_ call: FlutterMethodCall, _ result: @escaping FlutterResult) {
    switch call.method {
    case "filesDir":
      result(filesDir())
    case "isOnline":
      result(online)
    case "status":
      result(status())
    case "setTexts":
      result(nil)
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
      result(NSWorkspace.shared.open(link))
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  /// Application Support inside the app's sandbox container.
  private func filesDir() -> String? {
    guard let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
    else { return nil }
    try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
    return dir.path
  }

  private func keepScreenOn() -> Bool {
    UserDefaults.standard.object(forKey: Self.keepScreenOnKey) as? Bool ?? true
  }

  private func applyKeepScreenOn() {
    if keepScreenOn() {
      if awake == nil {
        awake = ProcessInfo.processInfo.beginActivity(
          options: [.idleDisplaySleepDisabled, .userInitiated],
          reason: "Prayer times board on screen")
      }
    } else if let a = awake {
      ProcessInfo.processInfo.endActivity(a)
      awake = nil
    }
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
