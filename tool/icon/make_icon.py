"""Generates the OutfitVault launcher icon (hanger, colours from the app theme).

Run from the repo root:  python tool/icon/make_icon.py
Writes legacy PNGs, adaptive-icon foreground + monochrome layers (Android 8+ /
13+ themed icons) into android/app/src/main/res. Needs Pillow.
"""
import math
import os
from PIL import Image, ImageDraw

RES = os.path.join('android', 'app', 'src', 'main', 'res')
BG = (168, 153, 131, 255)   # AppColors accent #A89983
FG = (255, 255, 255, 255)
S = 4                       # supersampling

DENSITIES = {'mdpi': 1, 'hdpi': 1.5, 'xhdpi': 2, 'xxhdpi': 3, 'xxxhdpi': 4}


def hanger(size, color, scale):
    """Hanger centred in a size x size transparent image."""
    W = size * S
    im = Image.new('RGBA', (W, W), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    c = W / 2
    u = W / 1024 * scale
    w = 52 * u
    dy = 80  # centres the shape vertically

    def P(x, y):
        return (c + (x - 512) * u, c + (y + dy - 512) * u)

    def stamp(path):
        for a, b in zip(path, path[1:]):
            n = max(2, int(math.dist(a, b) / (w * 0.08)))
            for k in range(n + 1):
                t = k / n
                x, y = a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t
                d.ellipse([x - w / 2, y - w / 2, x + w / 2, y + w / 2], fill=color)

    hook = [P(512 + 72 * math.cos(math.radians(155 + 295 * k / 240)),
              300 + 72 * math.sin(math.radians(155 + 295 * k / 240)))
            for k in range(241)]
    stamp(hook + [P(512, 430)])
    stamp([P(512, 430), P(226, 640), P(798, 640), P(512, 430)])
    return im.resize((size, size), Image.LANCZOS)


def legacy(size):
    W = size * S
    base = Image.new('RGBA', (W, W), (0, 0, 0, 0))
    ImageDraw.Draw(base).rounded_rectangle(
        [0, 0, W - 1, W - 1], radius=int(W * 0.22), fill=BG)
    base = base.resize((size, size), Image.LANCZOS)
    base.alpha_composite(hanger(size, FG, 1.1))
    return base


def main():
    for name, k in DENSITIES.items():
        folder = os.path.join(RES, f'mipmap-{name}')
        os.makedirs(folder, exist_ok=True)
        legacy(round(48 * k)).save(os.path.join(folder, 'ic_launcher.png'))
        fg = round(108 * k)  # adaptive layer: 108dp, safe zone 66dp circle
        hanger(fg, FG, 0.8).save(os.path.join(folder, 'ic_launcher_foreground.png'))
        hanger(fg, FG, 0.8).save(os.path.join(folder, 'ic_launcher_monochrome.png'))
    any_dpi = os.path.join(RES, 'mipmap-anydpi-v26')
    os.makedirs(any_dpi, exist_ok=True)
    with open(os.path.join(any_dpi, 'ic_launcher.xml'), 'w', encoding='utf-8') as f:
        f.write('<?xml version="1.0" encoding="utf-8"?>\n'
                '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
                '    <background android:drawable="@color/ic_launcher_background" />\n'
                '    <foreground android:drawable="@mipmap/ic_launcher_foreground" />\n'
                '    <monochrome android:drawable="@mipmap/ic_launcher_monochrome" />\n'
                '</adaptive-icon>\n')
    with open(os.path.join(RES, 'values', 'ic_launcher_background.xml'), 'w',
              encoding='utf-8') as f:
        f.write('<?xml version="1.0" encoding="utf-8"?>\n<resources>\n'
                '    <color name="ic_launcher_background">#A89983</color>\n'
                '</resources>\n')
    hanger_preview = legacy(512)
    hanger_preview.save(os.path.join('tool', 'icon', 'icon_512.png'))


if __name__ == '__main__':
    main()
