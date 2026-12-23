import 'dart:io';

/// The native wiring a TV build cannot lose: the signing key (updates install
/// only over the same key), the settings of the plugins that open the board by
/// itself, with the names a TV's older choices are kept under,
/// and "no screen orientation or camera required" (else Google Play drops
/// every TV).
/// The key files exist only on the owner's Mac; CI (`CI` set) skips that check.
List<String> nativeRules() => <String>[
  for (final String path in <String>[
    'android/prayer-times-release.jks',
    'android/key.properties',
  ])
    if (Platform.environment['CI'] == null && !File(path).existsSync())
      '$path  missing — updates only install over the same key',
  ..._manifest(),
];

List<String> _manifest() {
  final File file = File('android/app/src/main/AndroidManifest.xml');
  if (!file.existsSync()) {
    return <String>['${file.path}  missing'];
  }
  final String text = file.readAsStringSync();
  return <String>[
    for (final String feature in <String>[
      'screen.portrait',
      'screen.landscape',
      'camera',
      'camera.any',
      'camera.autofocus',
    ])
      if (!RegExp('android.hardware.$feature"\\s+android:required="false"')
          .hasMatch(text))
        '${file.path}  must say android.hardware.$feature is not required — '
            'Google Play drops every TV for a feature a TV lacks',
    for (final String needed in <String>[
      'android.permission.REQUEST_INSTALL_PACKAGES',
      'dev.recepteksi.open_on_wake.DEFAULT',
      'prayer_tv/autoStart',
      'prayer_tv/updating',
      'dev.recepteksi.app_host.KEEP_SCREEN_ON',
      'prayer_tv/keepScreenOn',
    ])
      if (!text.contains(needed))
        '${file.path}  lost $needed — the board must open by itself, stay lit and update '
            'itself, and keep what a TV chose before 1.23',
  ];
}
