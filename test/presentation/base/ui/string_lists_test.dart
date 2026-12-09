import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/string_lists.dart';
import 'package:prayer_times_tv/presentation/base/ui/values/l10n/strings.dart';

void main() {
  test('Turkish upper case keeps the dots on i', () {
    final String asr = strings.upper(strings.prayers[3]);
    final String isha = strings.upper(strings.prayers[5]);
    expect(asr, isNot(contains('I')));
    expect(isha, isNot(contains('İ')));
    expect(strings.untilPrayer(asr), startsWith('İKİNDİ'));
  });
}
