/// Where this copy of the app came from, which decides how it is updated:
/// [none] = the USB / Google Drive APK (updates itself from update.json) or
/// the web version; [play] = Google Play and [apple] = the App Store, which
/// alone may update their copies (both forbid self-updates), so the app only
/// looks for a newer version there and opens the store.
enum AppStoreEnum { none, play, apple }
