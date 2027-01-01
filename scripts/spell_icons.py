#!/usr/bin/env python3
"""Lays the painted icons of the abilities on one sheet, each in its frame.
usage: spell_icons.py FOLDER_OF_PICTURES [name=file ...]
A picture is FOLDER/name.jpg (any size). Missing ones are made from the old
symbols, so that the sheet is always whole. Order: NAMES in spell_icons.gd."""
import json, re, sys, pathlib
from PIL import Image, ImageDraw, ImageFilter, ImageEnhance
import numpy as np
root = pathlib.Path(__file__).resolve().parent.parent
src = (root/'spell_icons.gd').read_text()
names = re.findall(r'"([a-z_]+)"', re.search(r'const NAMES := \[(.*?)\]', src, re.S).group(1))
S, K = 128, 4
def rounded(n, r, grow=0):
    m = Image.new('L', (n*K, n*K), 0)
    ImageDraw.Draw(m).rounded_rectangle([grow*K, grow*K, (n-grow)*K-1, (n-grow)*K-1], r*K, fill=255)
    return m.resize((n, n), Image.LANCZOS)
outer, rim, inner = rounded(S, 14), rounded(S, 12, 2), rounded(S, 8, 8)
def frame():
    """Worn bronze: light from above, a dark line on both sides."""
    y, x = np.mgrid[0:S, 0:S]/(S-1)
    light = np.clip(1.25-(x*.35+y*.95), .25, 1.2)
    edge = np.minimum(np.minimum(x, 1-x), np.minimum(y, 1-y))*(S-1)
    bevel = np.where(edge < 5, 1.15, .72)
    rgb = np.stack([np.clip(v*light*bevel, 0, 255) for v in (196, 168, 122)]+[np.full((S, S), 255.)], -1)
    im = Image.fromarray(rgb.astype('uint8'), 'RGBA')
    out = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    out.paste((8, 6, 5, 255), (0, 0), outer)
    out.paste(im, (0, 0), rim)
    dark = rounded(S, 9, 7)
    out.paste((8, 6, 5, 255), (0, 0), dark)
    return out, inner
FRAME, HOLE = frame()
def dress(pic):
    pic = pic.convert('RGB')
    n = min(pic.size); pic = pic.crop(((pic.width-n)//2, (pic.height-n)//2, (pic.width+n)//2, (pic.height+n)//2))
    pic = pic.crop((int(n*.03),)*2+(int(n*.97),)*2).resize((S-14, S-14), Image.LANCZOS)
    pic = ImageEnhance.Color(pic).enhance(1.12); pic = ImageEnhance.Contrast(pic).enhance(1.1)
    pic = pic.filter(ImageFilter.UnsharpMask(1.2, 90, 2))
    a = np.asarray(pic).astype(float); m = S-14
    y, x = np.mgrid[0:m, 0:m]/(m-1)*2-1
    a *= (1-.42*np.clip((x**2+y**2-.75)/1.25, 0, 1))[..., None]
    edge = np.minimum(np.minimum(x+1, 1-x), np.minimum(y+1, 1-y))*m/2
    a *= np.clip(.55+edge/6, 0, 1)[..., None]
    cell = FRAME.copy(); full = Image.new('RGB', (S, S)); full.paste(Image.fromarray(a.clip(0, 255).astype('uint8')), (7, 7))
    cell.paste(full, (0, 0), HOLE)
    return cell
def main(folder):
    sheet = Image.new('RGBA', (S*8, S*-(-len(names)//8)), (0, 0, 0, 0)); missing = []
    for i, name in enumerate(names):
        if name == 'cornice':
            cell = FRAME.copy(); cell.paste((0, 0, 0, 0), (0, 0), HOLE)
        elif name == 'vuota':
            cell = FRAME.copy(); d = np.asarray(cell).astype(float); d[..., :3] *= .5; cell = Image.fromarray(d.astype('uint8'), 'RGBA')
            cell.paste((14, 11, 9, 150), (0, 0), HOLE)
        else:
            f = next((p for p in (folder/f'{name}{e}' for e in ('.jpg', '.webp', '.png')) if p.exists()), None)
            if not f:
                missing.append(name); cell = dress(Image.new('RGB', (64, 64), (90, 70, 60)))
            else: cell = dress(Image.open(f))
        sheet.paste(cell, (i % 8*S, i//8*S))
    sheet.save(root/'assets/icons/spells.webp', quality=92, method=6, exact=True)
    print('missing:', ' '.join(missing) or 'none', sheet.size)
main(pathlib.Path(sys.argv[1]))
