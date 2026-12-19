import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times_tv/domain/background/rules/background_rules.dart';

void main() {
  test('a photo id is a plain id or no photo', () {
    expect(BackgroundRules.clean('autumn-path'), 'autumn-path');
    expect(BackgroundRules.clean('kaaba2'), 'kaaba2');
    for (final String bad in <String>[
      '../../shared_prefs/x',
      'a/b',
      '..',
      'Autumn',
      '-x',
      'x-',
      'a--b',
      ' a',
    ]) {
      expect(BackgroundRules.clean(bad), isEmpty, reason: bad);
    }
  });
}
