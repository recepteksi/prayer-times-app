/// How an update check ended: nothing newer, installing, a newer version
/// waiting for the install permission, blocked by the TV, a newer version
/// waiting in the app store ([inStore]: Google Play / App Store copies), the
/// check failed, or updates are not set up in this build.
enum UpdateResultEnum {
  none,
  installing,
  needsPermission,
  blocked,
  inStore,
  error,
  notConfigured,
}
