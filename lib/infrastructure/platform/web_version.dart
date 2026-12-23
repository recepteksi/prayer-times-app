/// The version the web build was given (tool/build_web.sh passes pubspec's);
/// everywhere else the installed app knows its own.
abstract final class WebVersion {
  static const String name = String.fromEnvironment('APP_VERSION');
  static const int code = int.fromEnvironment('APP_BUILD');
}
