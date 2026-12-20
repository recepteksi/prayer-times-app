/// Outside the browser the bridge is never used (the Android side answers);
/// these keep the same shape so one import serves both builds.
abstract final class BrowserBridge {
  static bool online() => true;

  static Future<Map<String, String>> checkUpdate(int versionCode) async =>
      const <String, String>{'result': 'error'};

  static bool fullScreen() => false;

  static void toggleFullScreen() {}

  static Future<void> loadFonts() async {}

  static bool canPlayOpus() => false;

  static Future<String> audioBlobUrl(String url, {int? bytes}) async => url;

  static void rest({required bool on}) {}
}
