#!/usr/bin/env python3
"""Finds holes in the voice files: places where the position jumps ahead of the sound.
Players that count the sound are off by the size of every hole behind it (surah 6 of
one reader was 12 s off at its end, found 2026-12-22). Takes seconds for all files.

  python3 tool/quran/check_holes.py [reader ...]     exit code 1 when there is a hole
"""
import glob, os, struct, sys
from concurrent.futures import ProcessPoolExecutor

ONLINE = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'build', 'quran_online')
RATE, SMALLEST = 48000, 0.15  # a file's last page rounds up by less than 0.1 s


def samples(p):
    """Length of an Opus packet (RFC 6716, section 3.1)."""
    config, code = p[0] >> 3, p[0] & 3
    frame = ((480, 960, 1920, 2880)[config & 3] if config < 12
             else (480, 960)[config & 1] if config < 16 else (120, 240, 480, 960)[config & 3])
    return frame * (1 if code == 0 else p[1] & 63 if code == 3 else 2)


def holes(path):
    """[(second, length in seconds)]"""
    d = open(path, 'rb').read()
    at, packet, packets, counted, ahead, out = 0, b'', 0, 0, None, []
    while at < len(d):
        if d[at:at + 4] != b'OggS':
            raise ValueError(f'{path}: not an Ogg page at byte {at}')
        granule, n = struct.unpack_from('<q', d, at + 6)[0], d[at + 26]
        data = at + 27 + n
        for lacing in d[at + 27:data]:
            packet += d[data:data + lacing]
            data += lacing
            if lacing < 255:
                packets += 1
                counted += samples(packet) if packets > 2 and packet else 0  # 2 headers first
                packet = b''
        if packets > 2 and granule >= 0:
            jump = granule - counted - (granule - counted if ahead is None else ahead)
            if jump > SMALLEST * RATE:
                out.append((round(granule / RATE), round(jump / RATE, 1)))
            ahead = granule - counted
        at = data
    return path, out


if __name__ == '__main__':
    files = [f for r in sys.argv[1:] or ['*'] for f in sorted(glob.glob(os.path.join(ONLINE, r, '*.opus')))
             if not f.endswith('.tmp.opus')]
    with ProcessPoolExecutor(6) as pool:
        bad = [(p, h) for p, h in pool.map(holes, files, chunksize=8) if h]
    for p, h in bad:
        print(os.path.relpath(p, ONLINE), ', '.join(f'{s} s after {t} s' for t, s in h))
    print(f'{len(files)} files, {len(bad)} with holes')
    sys.exit(1 if bad or not files else 0)
