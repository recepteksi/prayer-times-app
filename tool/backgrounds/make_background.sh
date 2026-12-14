#!/usr/bin/env bash
# Makes the three files of a background photo for site/backgrounds:
#   <id>-l.jpg 2560x1440, <id>-p.jpg 1440x2560, <id>-s.jpg 480x270 (JPEG ~80).
# Usage: tool/backgrounds/make_background.sh <source image> <id> [focus 0..1]
# focus = where the upright crop is centred across the width (0.5 = middle).
# Uses macOS sips. The source should be at least 2560 px wide and 1440 high.
set -euo pipefail
src="$1"; id="$2"; focus="${3:-0.5}"
out="$(cd "$(dirname "$0")/../.." && pwd)/site/backgrounds"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
mkdir -p "$out"
sips -s format jpeg "$src" --out "$tmp/src.jpg" >/dev/null
read -r w h < <(sips -g pixelWidth -g pixelHeight "$tmp/src.jpg" | awk '/pixelWidth/{w=$2}/pixelHeight/{h=$2}END{print w, h}')
cover() { # in out width height: scale to cover, then crop the middle
  local iw ih
  read -r iw ih < <(sips -g pixelWidth -g pixelHeight "$1" | awk '/pixelWidth/{w=$2}/pixelHeight/{h=$2}END{print w, h}')
  if python3 -c "import sys; sys.exit(0 if $iw/$ih > $3/$4 else 1)"; then
    sips --resampleHeight "$4" "$1" --out "$2" >/dev/null
  else
    sips --resampleWidth "$3" "$1" --out "$2" >/dev/null
  fi
  sips -c "$4" "$3" -s formatOptions 80 "$2" --out "$2" >/dev/null
}
cover "$tmp/src.jpg" "$out/$id-l.jpg" 2560 1440
cw=$(python3 -c "print(min($w, round($h*9/16)))")
x=$(python3 -c "print(max(0, min($w-$cw, round($w*$focus - $cw/2))))")
sips -c "$h" "$cw" --cropOffset 0 "$x" "$tmp/src.jpg" --out "$tmp/up.jpg" >/dev/null
cover "$tmp/up.jpg" "$out/$id-p.jpg" 1440 2560
sips -z 270 480 -s formatOptions 78 "$out/$id-l.jpg" --out "$out/$id-s.jpg" >/dev/null
ls -l "$out/$id"-*.jpg
