# A spruce bough seen from above: root on the left, tip on the right.
# Grey needles with alpha. The game multiplies them by the tree's own colour.
import os, random, math, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
Q = int(os.environ.get('BIG', '1'))
random.seed(3); S = 2048
rgb = Image.new('L', (S, S), 60); a = Image.new('L', (S, S), 0)
D = ImageDraw.Draw(rgb); A = ImageDraw.Draw(a)
def needle(x, y, ang, l, v, w):
    p = [(x, y), (x + math.cos(ang) * l, y + math.sin(ang) * l)]
    D.line(p, fill=v, width=w); A.line(p, fill=255, width=w)
def twig(x, y, ang, l, depth):
    n = int(l / 5); bend = random.uniform(-.25, .25)
    for i in range(n):
        t = i / n; ang2 = ang + bend * t; x += math.cos(ang2) * 5; y += math.sin(ang2) * 5
        taper = 1 - .55 * t; sun = 95 + 110 * t
        for s in (1, -1):
            for _ in range(2):
                needle(x, y, ang2 + s * random.uniform(.55, 1.15), random.uniform(34, 58) * taper, int(max(20, min(255, sun + random.uniform(-45, 45)))), random.choice((5, 6, 7)))
        if depth and i % 9 == 5 and t < .8:
            s = 1 if (i // 9) % 2 else -1
            twig(x, y, ang2 + s * random.uniform(.6, .85), l * (1 - t) * random.uniform(.42, .6), depth - 1)
for layer in range(2):
    for i in range(17):
        t = i / 17; x = 40 + t * (S - 330)
        for s in (1, -1):
            reach = (S * .47) * (1 - t) ** .62 * (min(1, .45 + t * 4)) * random.uniform(.72, 1.05)
            twig(x + random.uniform(-25, 25), S / 2, s * random.uniform(.75, .98), reach, 1)
twig(20, S / 2, 0, S - 120, 0)
D.line([(0, S / 2), (S * .8, S / 2)], fill=40, width=16); A.line([(0, S / 2), (S * .8, S / 2)], fill=255, width=16)
im = Image.merge('RGBA', (rgb, rgb, rgb, a)).resize((512*Q, 512*Q), Image.LANCZOS)
p = np.asarray(im).astype(np.float32)
# Bleed colour under the transparent area so mipmaps keep clean edges.
al = p[..., 3:] / 255; blur = Image.fromarray((p[..., 0] * al[..., 0]).astype(np.uint8)).filter(ImageFilter.GaussianBlur(9*Q)); wa = Image.fromarray((al[..., 0] * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(9*Q))
fill = np.asarray(blur) / np.maximum(1, np.asarray(wa)) * 255
g = p[..., 0] * al[..., 0] + fill * (1 - al[..., 0]); out = np.dstack([g, g, g, p[..., 3]]).clip(0, 255).astype(np.uint8)
Image.fromarray(out, 'RGBA').save(sys.argv[1], quality=88, method=6, exact=True)
