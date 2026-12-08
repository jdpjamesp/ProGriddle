"""Checks: the brief's limits (sizes, legends of 16 or fewer, every letter in a legend), contrast numbers, and the
colour check picture (as drawn, three kinds of colour blindness, grey scale)."""
from PIL import Image
from lib import Canvas, contrast, lum
from palette import C, T, TONE, NAMED, hx
import ui as U
import frames as F
import pictures as P
from pic import PIC_HEX

MACHADO = {
    'deuteranopia': [[0.367322, 0.860646, -0.227968], [0.280085, 0.672501, 0.047413], [-0.011820, 0.042940, 0.968881]],
    'protanopia': [[0.152286, 1.052583, -0.204868], [0.114503, 0.786281, 0.099216], [-0.003882, -0.048116, 1.051998]],
    'tritanopia': [[1.255528, -0.076749, -0.178779], [-0.078411, 0.930809, 0.147602], [0.004733, 0.691367, 0.303900]],
}
SIZES = {'icon': (7, 7), 'token': (5, 5), 'coin': (16, 16), 'counter': (12, 12), 'icon8': (8, 8), 'pileicon': (12, 12),
         'lamp': (12, 12), 'mark': (9, 9), 'trash': (24, 24), 'cursor': (12, 12), 'crown': (24, 24), 'face': (24, 24)}


def lin(v):
    v /= 255.0
    return v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4


def unlin(v):
    v = max(0.0, min(1.0, v))
    v = 12.92 * v if v <= 0.0031308 else 1.055 * v ** (1 / 2.4) - 0.055
    return int(round(v * 255))


def sim(c, m):
    l = [lin(c[0]), lin(c[1]), lin(c[2])]
    return tuple(unlin(sum(m[i][j] * l[j] for j in range(3))) for i in range(3))


def grey(c):
    g = unlin(lum(c))
    return (g, g, g)


def legend_count(s):
    used = s.used()
    n = sum(1 for k in used if not k.isdigit() or k in s.legend and s.legend[k])
    n += sum(1 for k in used if k.isdigit() and not (k in s.legend and s.legend[k]))
    return n


def validate():
    bad = []
    for s in U.ALL.values():
        for ch in s.used():
            if not ch.isdigit() and ch not in s.legend:
                bad.append('%s: %s not in legend' % (s.name, ch))
            if ch.isdigit() and not (ch in s.legend and s.legend[ch]) and not s.row:
                bad.append('%s: tone %s without a row' % (s.name, ch))
        if legend_count(s) > 16:
            bad.append('%s: %d colours' % (s.name, legend_count(s)))
        mw, mh = SIZES[s.group]
        if s.width > mw or s.height > mh:
            bad.append('%s: %d x %d' % (s.name, s.width, s.height))
    for t in F.TYPES:
        for geo in (F.TABLE, F.ZOOM):
            rows = F.card_frame(t, geo)
            if len(rows) != geo['h'] or any(len(r) != geo['w'] for r in rows):
                bad.append('frame %s wrong size' % t)
            used = set(''.join(rows)) - set('.')
            if not used <= set('12345ABCD'):
                bad.append('frame %s: %s' % (t, used))
    for c in P.CARDS:
        for size in (P.SMALL, P.LARGE):
            rows = P.draw(c[0], size)
            if len(rows) != size[1] or any(len(r) != size[0] for r in rows):
                bad.append('picture %s wrong size' % c[0])
            if set(''.join(rows)) - set(PIC_HEX):
                bad.append('picture %s: stray letters' % c[0])
    return bad


PAIRS = [
    ('Text', 'Panel 3'), ('Text Dim', 'Panel 3'), ('Text Hi', 'Panel 3'), ('Text Warn', 'Panel 3'), ('Text Good', 'Panel 3'),
    ('Text', 'Panel 2'), ('Text Dim', 'Panel 2'), ('Text Dim', 'Mat'), ('Text Dim', 'Desk'), ('Text Hi', 'Desk'),
    ('Ink', 'Paper'), ('Ink', 'Lit 3'), ('Ink', 'Button 2'), ('Text Dim', 'Panel 2'), ('Paper', 'Treasure 3'),
    ('Paper', 'Victory 3'), ('Paper', 'Action 3'), ('Paper', 'Attack 3'), ('Paper', 'Reaction 3'), ('Paper', 'Curse 3'),
    ('Ink', 'Treasure 3'), ('Text', 'Badge'), ('Text Warn', 'Badge'), ('Paper', 'Seat 1 3'), ('Paper', 'Seat 2 3'),
    ('Paper', 'Seat 3 3'), ('Paper', 'Seat 4 3'), ('Slot', 'Mat'), ('Brass 2', 'Panel 2'),
]


def contrasts():
    return [(a, b, contrast(C(a), C(b))) for a, b in PAIRS]


def colour_check(path, shots):
    """shots: canvases (800 x 480) to show; each row: as drawn, deuteranopia, protanopia, tritanopia, grey."""
    n = len(shots)
    out = Image.new('RGB', (5 * 400 + 6 * 4, n * 240 + (n + 1) * 4), (0, 0, 0))
    for r, cv in enumerate(shots):
        im = cv.image(1).resize((400, 240), Image.NEAREST)
        variants = [im]
        for m in MACHADO.values():
            v = im.copy()
            px = v.load()
            cache = {}
            for y in range(v.size[1]):
                for x in range(v.size[0]):
                    c = px[x, y]
                    if c not in cache:
                        cache[c] = sim(c, m)
                    px[x, y] = cache[c]
            variants.append(v)
        g = im.copy()
        px = g.load()
        for y in range(g.size[1]):
            for x in range(g.size[0]):
                px[x, y] = grey(px[x, y])
        variants.append(g)
        for k, v in enumerate(variants):
            out.paste(v, (4 + k * 404, 4 + r * 244))
    out.save(path)


def count_distinct():
    vals = set(v.upper() for v in NAMED.values())
    return len(vals)


# ---------------------------------------------------------------------------------------------------- Rising Sun
SIZES_RS_ALL = dict(SIZES)


def validate_rs():
    """The same checks for the Rising Sun additions: the new sprites (ui_rs.RS), the six new frames at both sizes, the two landscape
    geometries, the Shadow back, and the 54 new pictures."""
    import ui_rs as R
    sizes = dict(SIZES, **R.SIZES_RS)
    bad = []
    for s in R.RS.values():
        for ch in s.used():
            if not ch.isdigit() and ch not in s.legend:
                bad.append('%s: %s not in legend' % (s.name, ch))
        if legend_count(s) > 16:
            bad.append('%s: %d colours' % (s.name, legend_count(s)))
        mw, mh = sizes[s.group]
        if s.width > mw or s.height > mh:
            bad.append('%s: %d x %d' % (s.name, s.width, s.height))
    jobs = [(t, g) for t in ('Duration', 'Shadow', 'Omen', 'Command') for g in (F.TABLE, F.ZOOM)]
    jobs += [(t, g) for t in ('Event', 'Prophecy') for g in (F.LAND_TABLE, F.LAND_ZOOM)]
    for t, geo in jobs:
        rows = F.card_frame(t, geo)
        if len(rows) != geo['h'] or any(len(r) != geo['w'] for r in rows):
            bad.append('frame %s wrong size' % t)
        if not set(''.join(rows)) - set('.') <= set('12345ABCD'):
            bad.append('frame %s: stray letters' % t)
    for geo in (F.TABLE, F.ZOOM):
        rows = F.card_back_shadow(geo)
        if len(rows) != geo['h'] or any(len(r) != geo['w'] for r in rows):
            bad.append('shadow back wrong size')
    for c in P.RISING:
        for size in (P.SMALL, P.LARGE):
            rows = P.draw(c[0], size)
            if len(rows) != size[1] or any(len(r) != size[0] for r in rows):
                bad.append('picture %s wrong size' % c[0])
            if set(''.join(rows)) - set(PIC_HEX):
                bad.append('picture %s: stray letters' % c[0])
    return bad


PAIRS_RS = [
    ('Ink', 'Duration 3'), ('Paper', 'Shadow 3'), ('Ink', 'Omen 3'), ('Ink', 'Command 3'), ('Ink', 'Event 3'),
    ('Paper', 'Prophecy 3'), ('Debt Text', 'Debt'), ('Text Warn', 'Panel 2'), ('Paper', 'Omen 4'), ('Omen 2', 'Panel 2'),
    ('Shadow 1', 'Mat'), ('Paper', 'Shadow 5'), ('Ink', 'Sun Disc'),
]


def contrasts_rs():
    return [(a, b, contrast(C(a), C(b))) for a, b in PAIRS_RS]
