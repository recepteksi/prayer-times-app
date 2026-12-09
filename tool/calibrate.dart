import 'dart:convert';
import 'dart:io';

import 'package:prayer_times_tv/domain/times/rules/prayer_calc_rules.dart';

/// Fits per-prayer offsets of [PrayerCalcRules] against Diyanet's official
/// table and reports the remaining error. Only errors that survive rounding
/// count. Run: `dart run tool/calibrate.dart`
void main(List<String> args) {
  final lat = args.isNotEmpty ? double.parse(args[0]) : 41.0082;
  final lng = args.length > 1 ? double.parse(args[1]) : 28.9784;
  final Map<String, Object?> data = jsonDecode(
    File('assets/data/times_9545.json').readAsStringSync(),
  ) as Map<String, Object?>;
  final List<Map<String, dynamic>> days = (data['days']! as List<Object?>)
      .cast<Map<String, dynamic>>();

  final base = PrayerCalcRules(latitude: lat, longitude: lng);
  final residuals = List.generate(6, (_) => <double>[]);
  for (final d in days) {
    final raw = base.rawMinutes(DateTime.parse(d['d'] as String));
    final t = (d['t'] as List).cast<String>();
    for (var i = 0; i < 6; i++) {
      final p = t[i].split(':');
      residuals[i].add(int.parse(p[0]) * 60 + int.parse(p[1]) - raw[i]);
    }
  }

  final offsets = <double>[];
  for (var i = 0; i < 6; i++) {
    var best = 0.0, bestScore = double.infinity;
    for (var o = -20.0; o <= 20.0; o += 0.05) {
      var score = 0.0;
      for (final r in residuals[i]) {
        final e = (r - o).abs();
        score += e > 0.5 ? e * e : 0;
      }
      if (score < bestScore) {
        bestScore = score;
        best = o;
      }
    }
    offsets.add(double.parse(best.toStringAsFixed(2)));
  }

  final tuned = PrayerCalcRules(
    latitude: lat,
    longitude: lng,
    offsetsMinutes: offsets,
  );
  final names = ['Fajr', 'Sunrise', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];
  final hist = List.generate(6, (_) => <int, int>{});
  for (final d in days) {
    final m = tuned.minutes(DateTime.parse(d['d'] as String));
    final t = (d['t'] as List).cast<String>();
    for (var i = 0; i < 6; i++) {
      final p = t[i].split(':');
      final err = m[i] - (int.parse(p[0]) * 60 + int.parse(p[1]));
      hist[i][err] = (hist[i][err] ?? 0) + 1;
    }
  }
  stdout.writeln('lat=$lat lng=$lng offsets=$offsets');
  for (var i = 0; i < 6; i++) {
    final keys = hist[i].keys.toList()..sort();
    stdout.writeln(
      '${names[i].padRight(7)} ${keys.map((k) => '${k >= 0 ? '+' : ''}$k:${hist[i][k]}').join('  ')}',
    );
  }
}
