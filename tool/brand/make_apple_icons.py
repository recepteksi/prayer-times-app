"""Makes the iPhone/iPad and Mac app icons from app_icon_1024.png (Pillow).

iOS: the full square icon, no transparency (App Store Connect refuses an alpha channel; iOS
rounds the corners itself). macOS: the icon as a rounded square on a transparent canvas with
Apple's margin (824 of 1024), like other Mac apps. Sizes come from each Contents.json.
iOS launch screen: the symbol (logo_symbol_transparent_2048_square.png) 160 pt wide on the
icon's navy (#0B1730, set in ios/Runner/Base.lproj/LaunchScreen.storyboard).
Run: python3 tool/brand/make_apple_icons.py
"""
import json, os
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", ".."))
icon = Image.open(os.path.join(HERE, "app_icon_1024.png")).convert("RGB")

def mac_master():
    body, radius = 824, 185
    canvas = Image.new("RGBA", (1024, 1024), (0, 0, 0, 0))
    mask = Image.new("L", (body, body), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, body - 1, body - 1), radius, fill=255)
    off = (1024 - body) // 2
    canvas.paste(icon.resize((body, body), Image.LANCZOS), (off, off), mask)
    return canvas

def fill(folder, master):
    meta = json.load(open(os.path.join(folder, "Contents.json")))
    for img in meta["images"]:
        if "filename" not in img:
            continue
        side = float(img["size"].split("x")[0]) * int(img["scale"].rstrip("x"))
        master.resize((round(side), round(side)), Image.LANCZOS).save(os.path.join(folder, img["filename"]))
        print(img["filename"], round(side))

fill(os.path.join(ROOT, "ios/Runner/Assets.xcassets/AppIcon.appiconset"), icon)
fill(os.path.join(ROOT, "macos/Runner/Assets.xcassets/AppIcon.appiconset"), mac_master())

symbol = Image.open(os.path.join(HERE, "logo_symbol_transparent_2048_square.png")).convert("RGBA")
symbol = symbol.crop(symbol.getbbox())
launch = os.path.join(ROOT, "ios/Runner/Assets.xcassets/LaunchImage.imageset")
for scale, name in ((1, "LaunchImage.png"), (2, "LaunchImage@2x.png"), (3, "LaunchImage@3x.png")):
    w = 160 * scale
    symbol.resize((w, round(symbol.height * w / symbol.width)), Image.LANCZOS).save(os.path.join(launch, name))
print("launch symbol 160 x %d pt" % round(symbol.height * 160 / symbol.width))
