"""Bi Bak uygulama ikonu: kobalt zeminde çini göz.

İrisi uygulamadaki dört yapraklı çini rozeti, göz bebeği mercan kırmızısı,
kenarı altın (okra) yaldız. Tüm platform boyutlarını üretir:

    python tool/make_icon.py

Çıktılar: iOS AppIcon, Android (klasik + uyarlanabilir), web ikonları,
ve mağaza/site için assets/brand/ altında büyük PNG'ler.
"""

import os
import re

from PIL import Image, ImageChops, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

COBALT_TOP = (0x22, 0x50, 0xB4)
COBALT_BOTTOM = (0x0E, 0x22, 0x58)
FRIT = (0xF7, 0xF2, 0xE6)
TURQ = (0x14, 0x97, 0xA0)
TURQ_DARK = (0x0B, 0x5F, 0x66)
BOLE = (0xC8, 0x37, 0x2D)
OCHRE = (0xD9, 0x9A, 0x2B)

S = 4096  # çizim çözünürlüğü (sonra küçültülür → pürüzsüz kenar)


def gradient(size, top, bottom):
    g = Image.new('RGB', (1, size))
    for y in range(size):
        t = y / (size - 1)
        g.putpixel((0, y), tuple(round(a + (b - a) * t) for a, b in zip(top, bottom)))
    return g.resize((size, size))


def vesica_mask(size, cx, cy, w, h):
    """İki dairenin kesişimi: badem biçimli göz."""
    r = ((w / 2) ** 2 + (h / 2) ** 2) / h
    off = r - h / 2
    a = Image.new('L', (size, size), 0)
    b = Image.new('L', (size, size), 0)
    ImageDraw.Draw(a).ellipse((cx - r, cy - off - r, cx + r, cy - off + r), fill=255)
    ImageDraw.Draw(b).ellipse((cx - r, cy + off - r, cx + r, cy + off + r), fill=255)
    return ImageChops.multiply(a, b)


def circle(draw, cx, cy, r, fill):
    draw.ellipse((cx - r, cy - r, cx + r, cy + r), fill=fill)


def petal_layer(size, cx, cy, length, width, angle_deg, fill):
    layer = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    # Yaprak merkezden dışa doğru uzanır.
    d.ellipse((cx - width / 2, cy - length, cx + width / 2, cy), fill=fill)
    return layer.rotate(angle_deg, center=(cx, cy), resample=Image.BICUBIC)


def draw_eye(img, cx, cy, scale):
    """Gözü img üzerine çizer. scale = gözün genişliği (piksel)."""
    size = img.size[0]
    w, h = scale, scale * 0.6

    # Yaldız kenar (biraz büyük badem) + çini zemin.
    rim = vesica_mask(size, cx, cy, w * 1.06, h * 1.1)
    img.paste(Image.new('RGB', img.size, OCHRE), (0, 0), rim)
    white = vesica_mask(size, cx, cy, w, h)
    img.paste(Image.new('RGB', img.size, FRIT), (0, 0), white)

    # İris: turkuaz, koyu halka; badem içine kırpılır.
    iris_r = h * 0.47
    iris = Image.new('RGBA', img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(iris)
    circle(d, cx, cy, iris_r, TURQ_DARK + (255,))
    circle(d, cx, cy, iris_r * 0.86, TURQ + (255,))
    for i in range(4):
        iris = Image.alpha_composite(
            iris, petal_layer(size, cx, cy, iris_r * 0.74, iris_r * 0.42, 45 + i * 90, FRIT + (255,)))
    d = ImageDraw.Draw(iris)
    circle(d, cx, cy, iris_r * 0.22, BOLE + (255,))
    alpha = ImageChops.multiply(iris.getchannel('A'), white)
    iris.putalpha(alpha)
    img.paste(iris, (0, 0), iris)


def background(size):
    return gradient(size, COBALT_TOP, COBALT_BOTTOM)


def render(size_px, full_bleed=True, eye_scale=0.74, transparent=False):
    if transparent:
        img = Image.new('RGBA', (S, S), (0, 0, 0, 0))
        base = Image.new('RGB', (S, S), (0, 0, 0))
        draw_eye(base, S / 2, S / 2, S * eye_scale)
        mask = vesica_mask(S, S / 2, S / 2, S * eye_scale * 1.06, S * eye_scale * 0.6 * 1.1)
        img.paste(base, (0, 0), mask)
    else:
        img = background(S) if full_bleed else Image.new('RGB', (S, S), COBALT_BOTTOM)
        # Gözün altına yumuşak gölge.
        shadow = vesica_mask(S, S / 2, S / 2 + S * 0.03, S * eye_scale * 1.06, S * eye_scale * 0.66)
        shadow = shadow.filter(ImageFilter.GaussianBlur(S * 0.03))
        img.paste(Image.new('RGB', img.size, (6, 16, 44)), (0, 0), shadow.point(lambda v: v * 0.55))
        draw_eye(img, S / 2, S / 2, S * eye_scale)
    return img.resize((size_px, size_px), Image.LANCZOS)


def save(img, path):
    full = os.path.join(ROOT, path)
    os.makedirs(os.path.dirname(full), exist_ok=True)
    img.save(full, optimize=True)
    print('yazıldı', path, img.size)


def main():
    master = render(1024)

    # iOS: saydamlık olmamalı.
    ios_dir = 'ios/Runner/Assets.xcassets/AppIcon.appiconset'
    for f in os.listdir(os.path.join(ROOT, ios_dir)):
        m = re.match(r'Icon-App-([\d.]+)x[\d.]+@(\d)x\.png', f)
        if m:
            px = round(float(m.group(1)) * int(m.group(2)))
            save(master.resize((px, px), Image.LANCZOS).convert('RGB'), f'{ios_dir}/{f}')

    # Android klasik ikon (yuvarlatılmış kare).
    dens = {'mdpi': 1, 'hdpi': 1.5, 'xhdpi': 2, 'xxhdpi': 3, 'xxxhdpi': 4}
    for name, k in dens.items():
        px = round(48 * k)
        icon = master.resize((px, px), Image.LANCZOS).convert('RGBA')
        mask = Image.new('L', (px * 4, px * 4), 0)
        ImageDraw.Draw(mask).rounded_rectangle((0, 0, px * 4 - 1, px * 4 - 1), radius=px * 4 * 0.22, fill=255)
        icon.putalpha(mask.resize((px, px), Image.LANCZOS))
        save(icon, f'android/app/src/main/res/mipmap-{name}/ic_launcher.png')

    # Android uyarlanabilir ikon: ön plan (güvenli alan %66) + arka plan.
    fg = render(1024, transparent=True, eye_scale=0.5)
    bg = render(1024, eye_scale=0.0001)
    for name, k in dens.items():
        px = round(108 * k)
        save(fg.resize((px, px), Image.LANCZOS), f'android/app/src/main/res/mipmap-{name}/ic_launcher_foreground.png')
        save(bg.resize((px, px), Image.LANCZOS), f'android/app/src/main/res/mipmap-{name}/ic_launcher_background.png')

    # Web
    save(master.resize((192, 192), Image.LANCZOS), 'web/icons/Icon-192.png')
    save(master.resize((512, 512), Image.LANCZOS), 'web/icons/Icon-512.png')
    maskable = render(512, eye_scale=0.6)
    save(maskable.resize((192, 192), Image.LANCZOS), 'web/icons/Icon-maskable-192.png')
    save(maskable, 'web/icons/Icon-maskable-512.png')
    save(master.resize((32, 32), Image.LANCZOS), 'web/favicon.png')

    # Mağaza / site
    save(master, 'assets/brand/icon-1024.png')


if __name__ == '__main__':
    main()
