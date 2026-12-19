import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times_tv/domain/announcement/rules/announcement_rules.dart';

void main() {
  test('a phone code is long, unambiguous and shown in two halves', () {
    final String code = AnnouncementRules.newCode(Random(7));
    expect(code.length, AnnouncementRules.codeLength);
    expect(code.split('').every(AnnouncementRules.alphabet.contains), isTrue);
    expect(code, isNot(matches(RegExp('[01OIL]'))));
    expect(
      AnnouncementRules.spaced(code),
      '${code.substring(0, 5)} '
      '${code.substring(5)}',
    );
    expect(AnnouncementRules.newCode(), isNot(AnnouncementRules.newCode()));
  });

  test('a text is kept within the lines and characters that fit the board', () {
    expect(
      AnnouncementRules.clean('  Cuma sohbeti \r\n saat 20:00  '),
      'Cuma sohbeti \n saat 20:00',
    );
    final String many = List<String>.generate(
      20,
      (int i) => 'satır $i',
    ).join('\n');
    expect(
      AnnouncementRules.clean(many).split('\n').length,
      AnnouncementRules.maxLines,
    );
    expect(
      AnnouncementRules.clean('a' * 900).length,
      AnnouncementRules.maxLength,
    );
  });
}
