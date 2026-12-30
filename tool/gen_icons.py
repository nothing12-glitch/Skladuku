#!/usr/bin/env python3
"""Generate PWA, Android and iOS icons from the F-Droid store icon.

Usage: python3 tool/gen_icons.py [web|android|ios|all]
Needs: Pillow (pip install pillow)
"""
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

from PIL import Image

ROOT = Path('.')
SRC = ROOT / 'fastlane/metadata/android/uk/images/icon.jpg'
BACKGROUND = (26, 22, 37, 255)  # AppColors.night
NIGHT_HEX = '#1A1625'

ANDROID_MIPMAPS = {
    'mipmap-mdpi': 48,
    'mipmap-hdpi': 72,
    'mipmap-xhdpi': 96,
    'mipmap-xxhdpi': 144,
    'mipmap-xxxhdpi': 192,
}
ANDROID_FOREGROUND = {
    'drawable-mdpi': 108,
    'drawable-hdpi': 162,
    'drawable-xhdpi': 216,
    'drawable-xxhdpi': 324,
    'drawable-xxxhdpi': 432,
}
IOS_APPICON = {
    'Icon-App-20x20@1x.png': 20,
    'Icon-App-20x20@2x.png': 40,
    'Icon-App-20x20@3x.png': 60,
    'Icon-App-29x29@1x.png': 29,
    'Icon-App-29x29@2x.png': 58,
    'Icon-App-29x29@3x.png': 87,
    'Icon-App-40x40@1x.png': 40,
    'Icon-App-40x40@2x.png': 80,
    'Icon-App-40x40@3x.png': 120,
    'Icon-App-60x60@2x.png': 120,
    'Icon-App-60x60@3x.png': 180,
    'Icon-App-76x76@1x.png': 76,
    'Icon-App-76x76@2x.png': 152,
    'Icon-App-76x76@3x.png': 228,
    'Icon-App-167x167@1x.png': 167,
    'Icon-App-83.5x83.5@2x.png': 167,
    'Icon-App-1024x1024@1x.png': 1024,
}


def source_square(size):
    img = Image.open(SRC).convert('RGBA')
    side = min(img.size)
    left = (img.width - side) // 2
    top = (img.height - side) // 2
    return img.crop((left, top, left + side, top + side)).resize((size, size), Image.LANCZOS)


def maskable(size, scale):
    canvas = Image.new('RGBA', (size, size), BACKGROUND)
    art = source_square(int(size * scale))
    off = (size - art.size[0]) // 2
    canvas.paste(art, (off, off), art)
    return canvas


def web():
    out = ROOT / 'web/icons'
    out.mkdir(parents=True, exist_ok=True)
    source_square(512).save(out / 'Icon-512.png')
    source_square(192).save(out / 'Icon-192.png')
    maskable(512, 0.62).save(out / 'Icon-maskable-512.png')
    maskable(192, 0.62).save(out / 'Icon-maskable-192.png')
    source_square(64).save(ROOT / 'web/favicon.png')
    print('web icons written')


def android():
    res = ROOT / 'android/app/src/main/res'
    if not res.exists():
        print('android/ missing — run flutter create --platforms=android first')
        return
    for folder, size in ANDROID_MIPMAPS.items():
        d = res / folder
        d.mkdir(parents=True, exist_ok=True)
        source_square(size).save(d / 'ic_launcher.png')
        source_square(size).save(d / 'ic_launcher_round.png')
    for folder, size in ANDROID_FOREGROUND.items():
        d = res / folder
        d.mkdir(parents=True, exist_ok=True)
        maskable(size, 0.60).save(d / 'ic_launcher_foreground.png')
    adaptive = (
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <background android:drawable="@color/ic_launcher_background"/>\n'
        '    <foreground android:drawable="@drawable/ic_launcher_foreground"/>\n'
        '</adaptive-icon>\n'
    )
    anydpi = res / 'mipmap-anydpi-v26'
    anydpi.mkdir(parents=True, exist_ok=True)
    for name in ('ic_launcher.xml', 'ic_launcher_round.xml'):
        path = anydpi / name
        path.write_text(adaptive, encoding='utf-8')
        ET.parse(path)
    colors = res / 'values'
    colors.mkdir(parents=True, exist_ok=True)
    (colors / 'ic_launcher_background.xml').write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n'
        f'    <color name="ic_launcher_background">{NIGHT_HEX}</color>\n</resources>\n',
        encoding='utf-8')
    print('android icons written')


def ios():
    set_dir = ROOT / 'ios/Runner/Assets.xcassets/AppIcon.appiconset'
    if not set_dir.exists():
        print('ios/ missing — run flutter create --platforms=ios first')
        return
    for name, size in IOS_APPICON.items():
        img = source_square(size)
        if size >= 1024:
            img.convert('RGB').save(set_dir / name)
        else:
            img.save(set_dir / name)
    print(f'ios icons written ({len(IOS_APPICON)} files)')


def main():
    target = sys.argv[1] if len(sys.argv) > 1 else 'all'
    if not SRC.exists():
        raise SystemExit(f'source icon not found: {SRC}')
    {'web': web, 'android': android, 'ios': ios,
     'all': lambda: (web(), android(), ios())}[target]()


if __name__ == '__main__':
    main()
