"""Bubu'nun Android kilit kartı için PNG çizimi (uygulamadaki çizimle aynı ölçüler).

    python tool/make_bubu_png.py
"""
import os
from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
K = 16  # süper örnekleme
W, H = 100, 124


def quad(p0, c, p1, n=24):
    return [((1 - t) ** 2 * p0[0] + 2 * (1 - t) * t * c[0] + t * t * p1[0],
             (1 - t) ** 2 * p0[1] + 2 * (1 - t) * t * c[1] + t * t * p1[1])
            for t in (i / n for i in range(1, n + 1))]


def cubic(p0, c1, c2, p1, n=48):
    out = []
    for i in range(1, n + 1):
        t = i / n
        mt = 1 - t
        out.append((mt ** 3 * p0[0] + 3 * mt * mt * t * c1[0] + 3 * mt * t * t * c2[0] + t ** 3 * p1[0],
                    mt ** 3 * p0[1] + 3 * mt * mt * t * c1[1] + 3 * mt * t * t * c2[1] + t ** 3 * p1[1]))
    return out


def body():
    pts = [(0, 60)]
    pts += cubic((0, 60), (0, 4), (100, 4), (100, 60))
    pts += [(100, 118)]
    for c, p in [((91, 106), (81, 118)), ((71, 130), (61, 118)), ((50, 106), (39, 118)),
                 ((29, 130), (19, 118)), ((9, 106), (0, 118))]:
        pts += quad(pts[-1], c, p)
    return pts


def draw():
    pad = 3
    img = Image.new('RGBA', ((W + 2 * pad) * K, (H + 2 * pad) * K), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    s = lambda pts: [((x + pad) * K, (y + pad) * K) for x, y in pts]
    d.polygon(s(body()), fill=(0xC9, 0xCC, 0xD6, 255), outline=(0x8C, 0x90, 0xA0, 255), width=2 * K)
    ink = (0x2D, 0x31, 0x42, 255)
    for x in (34, 68):
        d.ellipse(s([(x - 7, 48), (x + 7, 68)]), fill=ink)
        d.ellipse(s([(x + 2 - 2.6, 54 - 2.6), (x + 2 + 2.6, 54 + 2.6)]), fill=(255, 255, 255, 255))
    for x in (22, 80):
        d.ellipse(s([(x - 7, 72), (x + 7, 80)]), fill=(0xF2, 0xA7, 0xB8, 180))
    smile = [(44, 77)] + quad((44, 77), (51, 83), (58, 77))
    d.line(s(smile), fill=ink, width=3 * K, joint='curve')
    out = img.resize(((W + 2 * pad) * 2, (H + 2 * pad) * 2), Image.LANCZOS)
    path = os.path.join(ROOT, 'android/app/src/main/res/drawable-nodpi/bubu.png')
    os.makedirs(os.path.dirname(path), exist_ok=True)
    out.save(path, optimize=True)
    print('yazildi', path, out.size)


if __name__ == '__main__':
    draw()
