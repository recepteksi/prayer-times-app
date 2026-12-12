import 'package:flutter_test/flutter_test.dart';
import 'package:prayer_times_tv/domain/board/rules/network_time_rules.dart';

/// Reading a web server's time: the Date header, the round-trip middle, and
/// a correct device clock left untouched.
void main() {
  test('parses an RFC 1123 Date header as UTC', () {
    expect(
      NetworkTimeRules.parseHttpDate('Sat, 12 Dec 2026 15:04:19 GMT'),
      DateTime.utc(2026, 12, 12, 15, 4, 19),
    );
    expect(
      NetworkTimeRules.parseHttpDate('Sat, 1 Feb 2027 00:00:00 GMT'),
      DateTime.utc(2027, 2, 1),
    );
    expect(NetworkTimeRules.parseHttpDate('yesterday'), isNull);
    expect(
      NetworkTimeRules.parseHttpDate('Sat, 12 Foo 2026 15:04:19 GMT'),
      isNull,
    );
  });

  test('a TV eleven minutes behind gets an eleven-minute offset', () {
    final DateTime sent = DateTime.utc(2026, 12, 12, 14, 52);
    final Duration? o = NetworkTimeRules.offset(
      server: DateTime.utc(2026, 12, 12, 15, 3),
      sent: sent,
      received: sent.add(const Duration(milliseconds: 200)),
    );
    expect(o, const Duration(minutes: 11, milliseconds: 400));
  });

  test('a slow answer is not trusted', () {
    final DateTime sent = DateTime.utc(2026, 12, 12, 15);
    expect(
      NetworkTimeRules.offset(
        server: sent,
        sent: sent,
        received: sent.add(const Duration(seconds: 4)),
      ),
      isNull,
    );
  });

  test('a correct clock keeps a zero offset; a real error replaces it', () {
    const Duration zero = Duration.zero;
    expect(
      NetworkTimeRules.settle(zero, const Duration(milliseconds: 900)),
      zero,
    );
    expect(
      NetworkTimeRules.settle(zero, const Duration(minutes: -11)),
      const Duration(minutes: -11),
    );
  });
}
