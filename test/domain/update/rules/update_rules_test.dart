import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times_tv/domain/update/rules/update_rules.dart';

void main() {
  test('isNewer compares version names part by part', () {
    expect(UpdateRules.isNewer('1.9.4', '1.9.3'), isTrue);
    expect(UpdateRules.isNewer('1.10.0', '1.9.3'), isTrue);
    expect(UpdateRules.isNewer('2.0', '1.9.3'), isTrue);
    expect(UpdateRules.isNewer('1.9.3.1', '1.9.3'), isTrue);
  });

  test('isNewer is false for the same, an older or an unreadable version', () {
    expect(UpdateRules.isNewer('1.9.3', '1.9.3'), isFalse);
    expect(UpdateRules.isNewer('1.9.3+28', '1.9.3'), isFalse);
    expect(UpdateRules.isNewer('1.9.2', '1.9.3'), isFalse);
    expect(UpdateRules.isNewer('1.9', '1.9.0'), isFalse);
    expect(UpdateRules.isNewer('', '1.9.3'), isFalse);
    expect(UpdateRules.isNewer('beta', '1.9.3'), isFalse);
  });

  test('nearPrayer is true within the quiet minutes of a time', () {
    expect(UpdateRules.nearPrayer(<int>[600], 590), isTrue);
    expect(UpdateRules.nearPrayer(<int>[600], 580), isFalse);
  });
}
