import 'package:flutter/services.dart';

/// The one method channel to the Android side (MainActivity.kt), and the
/// version the web build was given (tool/build_web.sh passes pubspec's).
abstract final class PlatformChannel {
  static const MethodChannel channel = MethodChannel('prayer_tv/platform');
  static const String webVersionName = String.fromEnvironment('APP_VERSION');
  static const int webVersionCode = int.fromEnvironment('APP_BUILD');
}
