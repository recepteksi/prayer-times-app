import 'dart:io';

/// The native wiring a TV build cannot lose: the signing key (updates install
/// only over the same key), the Android pieces that open the board by itself,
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
      if (!RegExp(
        'android.hardware.$feature"\\s+android:required="false"',
      ).hasMatch(text))
        '${file.path}  must say android.hardware.$feature is not required — '
            'Google Play drops every TV for a feature a TV lacks',
    for (final String needed in <String>[
      'android.intent.action.BOOT_COMPLETED',
      'android.permission.REQUEST_INSTALL_PACKAGES',
    ])
      if (!text.contains(needed))
        '${file.path}  lost $needed — the board must open by itself and update itself',
  ];
}
