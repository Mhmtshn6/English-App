"""Verilen 1024x1024 logodan tüm uygulama ikonlarını üretir.

Kullanım: python -X utf8 tool/make_icon_from_image.py <logo.png|jpg>
Ana kopya assets/brand/icon-1024.png olarak saklanır.
"""
import os
import re
import sys

from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def save(img, path):
    full = os.path.join(ROOT, path)
    os.makedirs(os.path.dirname(full), exist_ok=True)
    img.save(full, optimize=True)
    print('yazıldı', path, img.size)


def gradient(size, top, bottom):
    g = Image.new('RGB', (1, size))
    for y in range(size):
        t = y / (size - 1)
        g.putpixel((0, y), tuple(round(top[i] + (bottom[i] - top[i]) * t) for i in range(3)))
    return g.resize((size, size))


def padded(master, scale, bg):
    """Logoyu küçültüp arka plan üstüne ortalar (uyarlanabilir/maskable ikon)."""
    s = master.size[0]
    out = bg.copy()
    k = round(s * scale)
    out.paste(master.resize((k, k), Image.LANCZOS), ((s - k) // 2, (s - k) // 2))
    return out


def main():
    src = sys.argv[1]
    master = Image.open(src).convert('RGB').resize((1024, 1024), Image.LANCZOS)
    top = master.getpixel((8, 8))
    bottom = master.getpixel((8, 1015))
    bg = gradient(1024, top, bottom)

    ios_dir = 'ios/Runner/Assets.xcassets/AppIcon.appiconset'
    for f in os.listdir(os.path.join(ROOT, ios_dir)):
        m = re.match(r'Icon-App-([\d.]+)x[\d.]+@(\d)x\.png', f)
        if m:
            px = round(float(m.group(1)) * int(m.group(2)))
            save(master.resize((px, px), Image.LANCZOS), f'{ios_dir}/{f}')

    dens = {'mdpi': 1, 'hdpi': 1.5, 'xhdpi': 2, 'xxhdpi': 3, 'xxxhdpi': 4}
    for name, k in dens.items():
        px = round(48 * k)
        icon = master.resize((px, px), Image.LANCZOS).convert('RGBA')
        mask = Image.new('L', (px * 4, px * 4), 0)
        ImageDraw.Draw(mask).rounded_rectangle((0, 0, px * 4 - 1, px * 4 - 1), radius=px * 4 * 0.22, fill=255)
        icon.putalpha(mask.resize((px, px), Image.LANCZOS))
        save(icon, f'android/app/src/main/res/mipmap-{name}/ic_launcher.png')

    # Uyarlanabilir: arka plan düz mavi geçiş, ön plan küçültülmüş logo.
    fg = padded(master, 0.82, bg)
    for name, k in dens.items():
        px = round(108 * k)
        save(fg.resize((px, px), Image.LANCZOS), f'android/app/src/main/res/mipmap-{name}/ic_launcher_foreground.png')
        save(bg.resize((px, px), Image.LANCZOS), f'android/app/src/main/res/mipmap-{name}/ic_launcher_background.png')

    save(master.resize((192, 192), Image.LANCZOS), 'web/icons/Icon-192.png')
    save(master.resize((512, 512), Image.LANCZOS), 'web/icons/Icon-512.png')
    maskable = padded(master, 0.8, bg).resize((512, 512), Image.LANCZOS)
    save(maskable.resize((192, 192), Image.LANCZOS), 'web/icons/Icon-maskable-192.png')
    save(maskable, 'web/icons/Icon-maskable-512.png')
    save(master.resize((32, 32), Image.LANCZOS), 'web/favicon.png')
    save(master, 'assets/brand/icon-1024.png')


if __name__ == '__main__':
    main()
