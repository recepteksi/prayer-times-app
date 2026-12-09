"""Makes every app and site icon from the logo masters in this folder (Pillow).

Masters: app_icon_1024.png (icon on navy), logo_symbol_transparent_2048_square.png
(symbol only), tv_banner_1280x720.png (Android TV banner), full_logo.png.
Run: python3 tool/brand/make_icons.py            (Android + site + web app)
     python3 tool/brand/make_icons.py --web-only (site + web app; Android res untouched)
v1.6.0/ keeps the masters that shipped in APK 1.6.0 (eight-point star on top, crescent in
the last arch); the current masters have the crescent on top and a cloud in the last arch.
"""
import os, sys
from PIL import Image
WEB_ONLY = "--web-only" in sys.argv

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
RES = os.path.join(ROOT, "android/app/src/main/res")
SITE = os.path.join(ROOT, "site")

icon = Image.open(os.path.join(HERE, "app_icon_1024.png")).convert("RGB")
symbol = Image.open(os.path.join(HERE, "logo_symbol_transparent_2048_square.png")).convert("RGBA")
banner = Image.open(os.path.join(HERE, "tv_banner_1280x720.png")).convert("RGB")
symbol = symbol.crop(symbol.getbbox())  # trim the empty border

def save(img, *parts, **kw):
    path = os.path.join(*parts)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.save(path, **kw)

def fit(img, box_w, box_h):
    s = min(box_w / img.width, box_h / img.height)
    return img.resize((max(1, round(img.width * s)), max(1, round(img.height * s))), Image.LANCZOS)

# Background colour of the icon, used behind the adaptive foreground.
bg = icon.getpixel((8, 8))
print("icon background #%02X%02X%02X" % bg)

for dpi, scale in {} if WEB_ONLY else {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}.items():
    # Legacy (Android 7) launcher icon: the full square icon.
    n = round(48 * scale)
    save(icon.resize((n, n), Image.LANCZOS), RES, f"mipmap-{dpi}", "ic_launcher.png")
    # Adaptive foreground: 108dp canvas, symbol inside the 66dp safe zone.
    c = round(108 * scale)
    fg = Image.new("RGBA", (c, c), (0, 0, 0, 0))
    sym = fit(symbol, c * 64 / 108, c * 58 / 108)
    fg.paste(sym, ((c - sym.width) // 2, (c - sym.height) // 2), sym)
    save(fg, RES, f"mipmap-{dpi}", "ic_launcher_foreground.png")

# Android TV banner: 320x180dp. The master has the Turkish name in it, so it is used for a
# Turkish TV only; every other language gets the symbol alone (the launcher shows the
# localized app name from values-xx/strings.xml).
plain = Image.new("RGB", banner.size, bg)
sym = fit(symbol, banner.width * 0.5, banner.height * 0.62)
plain.paste(sym, ((plain.width - sym.width) // 2, (plain.height - sym.height) // 2), sym)
for img, qualifier in () if WEB_ONLY else ((banner, "-tr"), (plain, "")):
    save(img.resize((640, 360), Image.LANCZOS), RES, f"drawable{qualifier}-xhdpi", "tv_banner.png")
    save(img, RES, f"drawable{qualifier}-xxxhdpi", "tv_banner.png")

# Site icons and link preview.
for n, name in [(32, "favicon-32.png"), (48, "favicon-48.png"), (180, "apple-touch-icon.png"),
                (192, "icon-192.png"), (512, "icon-512.png")]:
    save(icon.resize((n, n), Image.LANCZOS), SITE, name, optimize=True)
save(fit(symbol, 128, 128), SITE, "img", "logo-mark.png", optimize=True)
save(banner, SITE, "img", "og-banner.jpg", quality=86)

# Flutter web app (web/ is copied to site/app by tool/build_web.sh).
WEB = os.path.join(ROOT, "web")
save(icon.resize((48, 48), Image.LANCZOS), WEB, "favicon.png", optimize=True)
for n in (192, 512):
    for name in (f"Icon-{n}.png", f"Icon-maskable-{n}.png"):
        save(icon.resize((n, n), Image.LANCZOS), WEB, "icons", name, optimize=True)

if not WEB_ONLY:
  with open(os.path.join(RES, "values", "colors.xml"), "w") as fh:
    fh.write('<?xml version="1.0" encoding="utf-8"?>\n<resources>\n'
             '    <color name="icon_background">#%02X%02X%02X</color>\n</resources>\n' % bg)
