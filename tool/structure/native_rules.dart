import 'dart:io';

/// The native wiring a TV build cannot lose: the signing key (updates install
/// only over the same key), the Android pieces that open the board by itself,
/// and "no screen orientation required" (else Google Play drops every TV).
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
    for (final String screen in <String>['portrait', 'landscape'])
      if (!RegExp(
        'android.hardware.screen.$screen"\\s+android:required="false"',
      ).hasMatch(text))
        '${file.path}  must say android.hardware.screen.$screen is not required — '
            'a library that locks a screen to one side makes Google Play drop every TV',
    for (final String needed in <String>[
      'android.intent.action.BOOT_COMPLETED',
      'android.permission.REQUEST_INSTALL_PACKAGES',
    ])
      if (!text.contains(needed))
        '${file.path}  lost $needed — the board must open by itself and update itself',
  ];
}
