#!/usr/bin/env python3
"""How exact is our aligner? Aligns Alafasy's chapters (which quran.com timed by hand) and
compares word starts. Prints median / 90th-percentile error in ms.

    tool/quran/.venv/bin/python tool/quran/align_accuracy.py 1 112 113 114 ...
"""
import json, os, subprocess, sys, tempfile

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import align  # noqa: E402

CACHE = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'cache')


def main(surahs):
    errors = []
    for s in surahs:
        ts = json.load(open(os.path.join(CACHE, 'timings', '7', f'{s}.json')))['audio_file']['timestamps']
        mp3 = os.path.join(CACHE, 'audio', '7', f'{s}.mp3')
        for t in ts:
            n = int(t['verse_key'].split(':')[1])
            segs = [x for x in t['segments'] if len(x) == 3]
            words = align.ayah_words(s, n)
            if not segs or len(set(x[0] for x in segs)) != len(segs):
                continue  # skip ayahs where the reciter repeats words
            a, b = t['timestamp_from'], t['timestamp_to']
            with tempfile.NamedTemporaryFile(suffix='.wav') as f:
                subprocess.run(['ffmpeg', '-hide_banner', '-loglevel', 'error', '-y', '-i', mp3, '-ss', f'{a / 1000:.3f}',
                                '-to', f'{b / 1000:.3f}', '-ac', '1', '-ar', '16000', f.name], check=True)
                got = align.align(f.name, words)
            for w, s0, _ in segs:
                if 1 <= w <= len(got):
                    errors.append(abs(got[w - 1][0] + a - s0))
    errors.sort()
    n = len(errors)
    print(f'words: {n}  median error: {errors[n // 2]} ms  90%: {errors[int(n * .9)]} ms  within 300 ms: {100 * sum(e <= 300 for e in errors) / n:.0f}%')


if __name__ == '__main__':
    main([int(x) for x in sys.argv[1:]] or [1, 112, 113, 114])
