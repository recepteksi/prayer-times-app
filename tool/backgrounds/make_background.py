#!/usr/bin/env python3
"""Makes the three files of a background photo for site/backgrounds.

  <id>-l.jpg 2560x1440 (wide screens), <id>-p.jpg 1440x2560 (upright
  screens), <id>-s.jpg 480x270 (picker preview); progressive JPEG.

Usage: python3 tool/backgrounds/make_background.py <source> <id> [focus]
focus (0..1) is where the upright crop is centred across the width.
Needs Pillow (pip install pillow). The source should be at least 2560 px
wide; smaller ones are scaled up.
"""
import os
import sys

from PIL import Image, ImageOps

QUALITY = 80
PREVIEW_QUALITY = 78
WIDE = (2560, 1440)
UPRIGHT = (1440, 2560)
PREVIEW = (480, 270)
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..',
                   'site', 'backgrounds')


def cover(img, size, focus_x=0.5):
    """Scales img to cover size, then crops it there around focus_x."""
    w, h = img.size
    tw, th = size
    scale = max(tw / w, th / h)
    sw, sh = round(w * scale), round(h * scale)
    img = img.resize((sw, sh), Image.LANCZOS)
    left = min(max(round(sw * focus_x - tw / 2), 0), sw - tw)
    top = (sh - th) // 2
    return img.crop((left, top, left + tw, top + th))


def save(img, path, quality):
    img.save(path, 'JPEG', quality=quality, optimize=True, progressive=True,
             subsampling='4:2:0')


def make(img, pid, focus=0.5, out=OUT):
    """Writes <pid>-l/-p/-s.jpg for an opened image into out."""
    os.makedirs(out, exist_ok=True)
    img = ImageOps.exif_transpose(img).convert('RGB')
    wide = cover(img, WIDE)
    save(wide, os.path.join(out, f'{pid}-l.jpg'), QUALITY)
    save(cover(img, UPRIGHT, focus), os.path.join(out, f'{pid}-p.jpg'), QUALITY)
    save(wide.resize(PREVIEW, Image.LANCZOS),
         os.path.join(out, f'{pid}-s.jpg'), PREVIEW_QUALITY)


def main():
    src, pid = sys.argv[1], sys.argv[2]
    focus = float(sys.argv[3]) if len(sys.argv) > 3 else 0.5
    make(Image.open(src), pid, focus)


if __name__ == '__main__':
    main()
