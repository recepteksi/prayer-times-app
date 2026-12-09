// The recitation data in the app (assets/quran_audio/index.json) must match the text
// the board shows, or the highlight lands on the wrong word.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Known faults in the source's word timings (quran.com, Alafasy), online chapters
/// only: those words were not highlighted. All filled by our own aligner since
/// 2026-12-05 (tool/quran/patch_qdc.py); the list stays empty.
const _knownSourceFaults = <String>{};

void main() {
  final index = jsonDecode(
    File('assets/quran_audio/index.json').readAsStringSync(),
  ) as Map;
  final words = <int, List<int>>{}; // surah → word count per ayah
  List<int> wordCounts(int s) => words[s] ??= [
    for (final a
        in (jsonDecode(
              File(
                '../quran_sync/assets/quran/s${s.toString().padLeft(3, '0')}.json',
              ).readAsStringSync(),
            ) as Map)['ayahs']
            as List)
      ((a as Map)['w'] as List).length,
  ];

  final reciters = (index['reciters'] as List).cast<Map<String, Object?>>();
  for (final r in reciters) {
    test('${r['id']}: every clip\'s timings fit its ayahs and the shown words', () {
      final problems = <String>[];
      final clips = (r['clips'] as List).cast<Map<String, Object?>>();
      final online = <int>{};
      for (final c in clips) {
        final s = c['s'] as int, from = c['from'] as int, to = c['to'] as int;
        final where = '$s:$from-$to ${c['file'] ?? 'online'}';
        if (c['file'] == null) online.add(s);
        final ayahs = (c['ayahs'] as List).cast<List<Object?>>();
        if (ayahs.length != to - from + 1) {
          problems.add('$where: ${ayahs.length} ayah timings');
        }
        var lastEnd = -1;
        for (final a in ayahs) {
          final n = a[0] as int, start = a[1] as int, end = a[2] as int;
          final w = (a[3] as List).cast<int>();
          if (start < lastEnd - 300 || end <= start) {
            problems.add('$where ayah $n: $start–$end out of order');
          }
          lastEnd = end;
          final count = wordCounts(s)[n - 1];
          for (var i = 0; i + 2 < w.length; i += 3) {
            if (w[i] < 1 || w[i] > count) {
              problems.add('$where ayah $n: word ${w[i]} of $count');
            }
            if (w[i + 1] < start - 300 || w[i + 2] > end + 300) {
              problems.add('$where ayah $n: word ${w[i]} outside its ayah');
            }
            if (w[i + 2] < w[i + 1]) {
              problems.add(
                '$where ayah $n: word ${w[i]} ends before it starts',
              );
            }
          }
          final covered = {for (var i = 0; i + 2 < w.length; i += 3) w[i]};
          if (covered.length < count * .8) {
            problems.add(
              '$where ayah $n: only ${covered.length}/$count words timed',
            );
          }
        }
        if (c['basmalaEnd'] case final int b
            when b > ((ayahs.first[1] as int) + 300)) {
          problems.add(
            '$where: basmala ends after ayah ${ayahs.first[0]} starts',
          );
        }
        // Online: a whole-surah file. Our own copies (Drive) are downloads with a known
        // size (checked on arrival); browsers keep the original quran.com MP3.
        if (c['file'] == null) {
          final url = c['url'] as String? ?? '';
          if (!url.startsWith('https://')) problems.add('$where: url $url');
          if (c['download'] == true && ((c['bytes'] as int?) ?? 0) <= 0) {
            problems.add('$where: download without size');
          }
          final web = c['webUrl'] as String?;
          if (web != null && !web.endsWith('/$s.mp3')) {
            problems.add('$where: webUrl $web');
          }
          if (!url.contains('drive.usercontent') && !url.endsWith('/$s.mp3')) {
            problems.add('$where: url $url');
          }
        }
      }
      problems.removeWhere(_knownSourceFaults.contains);
      expect(problems, isEmpty, reason: problems.take(20).join('\n'));
      // The default (first) reciter reads everything; another may record part of the
      // Quran (İsmail Biçer), the default one standing in for the rest.
      if (identical(r, reciters.first)) {
        expect(online, {
          for (var s = 1; s <= 114; s++) s,
        }, reason: 'the whole Quran must be playable');
      } else {
        expect(online, isNotEmpty);
      }
    });
  }
}
