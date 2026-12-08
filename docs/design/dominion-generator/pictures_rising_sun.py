"""The 54 pictures of Rising Sun, in the same woodcut style and on the same 24 colour picture palette as pictures.py:
29 kingdom cards (the last four are base cards in the old medieval look), 10 Events and 15 Prophecies.
Each function draws both sizes: the table picture (48 x 28) has fewer and thicker shapes, the zoom picture (112 x 72) has the detail.
pictures.py imports RISING (via rising()) and keeps it apart from CARDS, so the classic game's lists do not change."""
import math
from pic import rect, ellipse, disc, poly, capsule, minus, union


def rising(h):
    """Binds the scene helpers of pictures.py (sky, hills, interior), which cannot be imported from here without a circle."""
    sky, hills, interior = h

    # ------------------------------------------------------------------------------------------------ shared helpers
    def k(p, small, big):
        """A size: the first number at table size, the second at zoom size."""
        return big if p.big else small

    def dusk_sky(p, horizon, stars=True):
        """The night sky of the eastern pictures: dusk, with a far band and a few stars."""
        p.band(0, horizon, 'X')
        p.dither_row(horizon - 1, 'M', 0)
        if stars and p.big:
            for x, y in ((9, 5), (31, 11), (52, 4), (77, 9), (98, 6), (104, 17), (20, 18)):
                if y < horizon - 3:
                    p.set(x, y, 'K')

    def dawn_sky(p, horizon):
        """A dawn sky: paper at the top, then a dithered band of copper light, then the far colour."""
        p.band(0, horizon, 'C')
        p.band(int(horizon * 0.55), horizon, 'Q')
        p.dither_row(int(horizon * 0.55) - 1, 'Q', 0)
        p.dither_row(horizon - 1, 'D', 1)

    def mountain(p, cx, base, half, top, mat='stone', snow=True):
        m = poly([(cx - half, base), (cx, top), (cx + half, base)])
        p.obj(m, mat, outline=False)
        if snow:
            cap = [(x, y) for x, y in m if y < top + (base - top) * 0.3]
            for x, y in cap:
                if (y < top + (base - top) * 0.22) or (x + y) % 3 == 0:
                    p.set(x, y, 'B')
        return m

    def roof(p, x0, x1, y, hgt, mat='roof', curl=None):
        """An eastern roof: a wide hip with upswept eaves, the eave line at y, the ridge hgt above it."""
        w = x1 - x0
        c = curl if curl is not None else max(1.0, w * 0.06)
        pts = [(x0 - c, y - c * 0.8), (x0 + w * 0.08, y + 0.5), (x1 - w * 0.08, y + 0.5), (x1 + c, y - c * 0.8),
               (x1 - w * 0.2, y - hgt), (x0 + w * 0.2, y - hgt)]
        return p.obj(poly(pts), mat)

    def shoji(p, x, y, w, hgt, step=None):
        """A paper screen in a wooden frame: Paper with wood lattice lines."""
        p.obj(rect(x, y, w, hgt), ('B', 'B', 'K'))
        s = step or k(p, 4, 7)
        for xx in range(int(x) + s, int(x + w), s):
            p.line((xx, y), (xx, y + hgt - 1), 'I')
        for yy in range(int(y) + s, int(y + hgt), s):
            p.line((x, yy), (x + w - 1, yy), 'I')

    def lantern(p, cx, cy, r, mat='red', lit=True):
        """A round paper lantern with dark caps and a cord."""
        p.line((cx, cy - r * 1.9), (cx, cy - r), 'A')
        p.obj(ellipse(cx, cy, r * 0.9, r), mat)
        if p.big:
            for dy in (-0.4, 0.15):
                p.line((cx - r * 0.7, cy + r * dy), (cx + r * 0.7, cy + r * dy), MAT_SHADE(mat))
        p.fill(rect(cx - r * 0.45, cy - r - 1, r * 0.9 + 1, 1 if not p.big else 2), 'A')
        p.fill(rect(cx - r * 0.45, cy + r, r * 0.9 + 1, 1 if not p.big else 2), 'A')
        if lit and p.big:
            p.set(cx - r * 0.35, cy - r * 0.35, 'N')

    def MAT_SHADE(mat):
        from pic import MAT
        return MAT[mat][2] if isinstance(mat, str) else mat[2]

    def person(p, cx, base, hgt, robe='red', hat=None, face=True, arms=None, sash=None):
        """A standing figure in a robe, about hgt pixels tall, feet on base. hat: None, 'straw', 'tall', 'hood', 'hair'.
        Returns the head centre and radius."""
        hr = max(1.5, hgt * 0.12)
        hy = base - hgt + hr
        body = poly([(cx - hgt * 0.13, base - hgt * 0.78), (cx + hgt * 0.13, base - hgt * 0.78),
                     (cx + hgt * 0.24, base), (cx - hgt * 0.24, base)])
        p.obj(body, robe)
        if sash and p.big:
            p.fill(rect(cx - hgt * 0.16, base - hgt * 0.5, hgt * 0.32, max(1, hgt * 0.05)), sash)
        if face:
            p.obj(disc(cx, hy, hr), ('Q', 'Q', 'H'))
        else:
            p.obj(disc(cx, hy, hr), ('X', 'X', 'A'))
        if hat == 'straw':
            p.obj(poly([(cx - hr * 2.6, hy - hr * 0.2), (cx, hy - hr * 2.1), (cx + hr * 2.6, hy - hr * 0.2)]), 'straw')
        elif hat == 'tall':
            p.obj(poly([(cx - hr * 0.8, hy - hr * 0.6), (cx - hr * 0.6, hy - hr * 2.6), (cx + hr * 0.7, hy - hr * 2.2),
                        (cx + hr * 0.8, hy - hr * 0.6)]), ('M', 'X', 'A'))
        elif hat == 'hair':
            p.obj(minus(disc(cx, hy - hr * 0.2, hr * 1.05), rect(cx - hr, hy - hr * 0.1, hr * 2.2, hr * 2)), ('X', 'X', 'A'), outline=False)
            p.obj(disc(cx, hy - hr * 1.35, hr * 0.5), ('X', 'X', 'A'))
        elif hat == 'hood':
            p.obj(minus(disc(cx, hy, hr * 1.35), rect(cx - hr * 0.8, hy - hr * 0.3, hr * 1.6, hr * 0.8)), ('M', 'X', 'A'))
        return cx, hy, hr

    def water(p, y, mat=('U', 'V', 'W'), ripple=True):
        m = rect(-1, y, p.w + 2, p.h - y + 1)
        p.obj(m, mat, outline=False)
        if ripple:
            step = k(p, 6, 9)
            for j, yy in enumerate(range(int(y) + 2, p.h, k(p, 3, 4))):
                for x in range((j * 4) % step, p.w, step):
                    p.line((x, yy), (x + k(p, 1, 3), yy), 'U' if j % 2 else 'W')

    def blossom(p, x, y, r=None):
        r = r or k(p, 1.0, 1.8)
        p.obj(disc(x, y, r), ('B', 'Q', 'Q'), outline=False)
        p.set(x, y, 'S')

    def coin(p, cx, cy, r, holed=False):
        p.obj(ellipse(cx, cy, r, r * 0.9), 'gold')
        if holed and r > 2:
            p.fill(rect(cx - r * 0.25, cy - r * 0.25, max(1, r * 0.5), max(1, r * 0.5)), 'A')

    def bale(p, cx, cy, rw, rh):
        """A straw rice bale on its side, tied with two cords."""
        p.obj(ellipse(cx, cy, rw, rh), 'straw')
        if p.big:
            p.hatch(ellipse(cx, cy, rw, rh), 'P', step=4, slope=0, where=lambda x, y: y > cy)
        for f in (-0.45, 0.45):
            p.line((cx + rw * f, cy - rh + 0.5), (cx + rw * f, cy + rh - 0.5), 'J', 1 if not p.big else 2)
        p.obj(ellipse(cx + rw * 0.92, cy, max(1, rw * 0.14), rh * 0.8), ('N', 'O', 'P'))

    def stepping_ground(p, y, mat='stone'):
        m = rect(-1, y, p.w + 2, p.h - y + 1)
        p.obj(m, mat)
        if p.big:
            p.hatch(m, MAT_SHADE(mat), step=5, where=lambda x, yy: yy > y + 2)

    # ================================================================================================ kingdom cards
    def alley(p):
        w, h_, big = p.w, p.h, p.big
        dusk_sky(p, h_)
        # the far end: a bright strip of street under a dusk sky
        p.obj(rect(w * 0.42, h_ * 0.3, w * 0.16, h_ * 0.7), ('C', 'D', 'D'), outline=False)
        # two tall walls closing in, dark wood with shoji windows, and the eaves above
        for flip in (False, True):
            def fx(v):
                return w - w * v if flip else w * v
            wall = poly([(fx(-0.02), -1), (fx(0.42), h_ * 0.22), (fx(0.42), h_ * 0.84), (fx(-0.02), h_ + 1)])
            p.obj(wall, 'darkwood')
            if big:
                for v in (0.08, 0.2, 0.32):
                    top = h_ * (0.02 + v * 0.5)
                    p.line((fx(v), top), (fx(v), h_ - top * 0.4), 'X')
            win = poly([(fx(0.1), h_ * 0.34), (fx(0.3), h_ * 0.38), (fx(0.3), h_ * 0.58), (fx(0.1), h_ * 0.6)])
            p.obj(win, ('N', 'O', 'P'))
            if big:
                p.line((fx(0.2), h_ * 0.36), (fx(0.2), h_ * 0.59), 'J')
                p.line((fx(0.1), h_ * 0.47), (fx(0.3), h_ * 0.48), 'J')
            eave = poly([(fx(-0.02), -1), (fx(0.46), h_ * 0.18), (fx(0.46), h_ * 0.24), (fx(-0.02), h_ * 0.08)])
            p.obj(eave, ('M', 'X', 'A'))
        # the stepping stones leading in
        for i, (fy, r) in enumerate(((0.95, 0.09), (0.86, 0.065), (0.79, 0.05))):
            p.obj(ellipse(w * (0.5 + (0.02 if i % 2 else -0.02)), h_ * fy, w * r, h_ * r * 0.9), 'stone')
        # one red lantern on a bracket
        p.line((w * 0.58, h_ * 0.3), (w * 0.66, h_ * 0.3), 'A')
        lantern(p, w * 0.66, h_ * (0.44 if big else 0.46), k(p, 3, 6))

    def aristocrat(p):
        w, h_, big = p.w, p.h, p.big
        # a gold folding screen behind, panel by panel
        p.band(0, h_, 'O')
        for i in range(6):
            x0 = w * i / 6.0
            p.fill(rect(x0, 0, 1, h_), 'P')
            if big:
                p.obj(ellipse(x0 + w / 12.0, h_ * (0.24 + 0.08 * (i % 2)), w * 0.04, h_ * 0.05), ('B', 'K', 'L'), outline=False)
        p.obj(rect(-1, h_ * 0.86, w + 2, h_ * 0.2), 'darkwood')
        # the courtier: a tall black cap, a wide robe in tiers, a closed fan held up
        cx = w * 0.5
        robe = poly([(cx - w * 0.1, h_ * 0.42), (cx + w * 0.1, h_ * 0.42), (cx + w * 0.3, h_ * 1.02), (cx - w * 0.3, h_ * 1.02)])
        p.obj(robe, 'red')
        p.obj(poly([(cx - w * 0.06, h_ * 0.42), (cx + w * 0.06, h_ * 0.42), (cx + w * 0.12, h_ * 1.02), (cx - w * 0.12, h_ * 1.02)]), ('B', 'K', 'L'))
        if big:
            for y in (0.62, 0.78, 0.94):
                p.line((cx - w * (0.12 + y * 0.18), h_ * y), (cx - w * 0.07, h_ * y), 'T')
                p.line((cx + w * 0.07, h_ * y), (cx + w * (0.12 + y * 0.18), h_ * y), 'T')
            p.obj(disc(cx - w * 0.18, h_ * 0.7, 2.5), 'gold')
            p.obj(disc(cx + w * 0.18, h_ * 0.7, 2.5), 'gold')
        face = ellipse(cx, h_ * 0.33, w * 0.065, h_ * 0.12)
        p.obj(face, ('Q', 'Q', 'H'))
        p.obj(poly([(cx - w * 0.05, h_ * 0.23), (cx - w * 0.035, h_ * 0.02), (cx + w * 0.045, h_ * 0.05), (cx + w * 0.05, h_ * 0.23)]), ('M', 'X', 'A'))
        if big:
            p.set(cx - 3, h_ * 0.33, 'A')
            p.set(cx + 3, h_ * 0.33, 'A')
            p.line((cx - 1, h_ * 0.4), (cx + 1, h_ * 0.4), 'T')
        # the fan, held up to the right
        p.obj(capsule((cx + w * 0.12, h_ * 0.56), (cx + w * 0.22, h_ * 0.26), k(p, 0.9, 2.0)), 'wood')
        p.obj(disc(cx + w * 0.12, h_ * 0.56, k(p, 1.6, 3.5)), ('Q', 'Q', 'H'))

    def artist(p):
        w, h_, big = p.w, p.h, p.big
        interior(p)
        p.obj(rect(-1, h_ * 0.82, w + 2, h_ * 0.2), ('H', 'H', 'I'))
        if big:
            p.hatch(rect(0, h_ * 0.85, w, h_ * 0.15), 'I', step=6, slope=0)
        # a hanging scroll with an ink mountain on it
        sx, sw = w * 0.14, w * 0.36
        p.obj(rect(sx - 2, h_ * 0.06, sw + 4, k(p, 2, 3)), 'darkwood')
        p.obj(rect(sx, h_ * 0.08, sw, h_ * 0.62), ('B', 'B', 'K'))
        p.obj(rect(sx - 2, h_ * 0.7, sw + 4, k(p, 2, 3)), 'darkwood')
        m = poly([(sx + sw * 0.1, h_ * 0.58), (sx + sw * 0.45, h_ * 0.2), (sx + sw * 0.62, h_ * 0.38), (sx + sw * 0.72, h_ * 0.32),
                  (sx + sw * 0.92, h_ * 0.58)])
        p.fill(m, 'L')
        p.fill([(x, y) for x, y in m if y < h_ * 0.3], 'M')
        p.obj(disc(sx + sw * 0.75, h_ * 0.18, k(p, 1.5, 3.5)), ('S', 'S', 'T'), outline=False)
        if big:
            for yy in (0.62, 0.65):
                p.line((sx + sw * 0.15, h_ * yy), (sx + sw * 0.5, h_ * yy), 'L')
        # the low desk with the ink stone and a brush in a hand
        p.obj(rect(w * 0.52, h_ * 0.62, w * 0.44, h_ * 0.08), 'darkwood')
        p.obj(rect(w * 0.55, h_ * 0.7, k(p, 2, 4), h_ * 0.14), 'darkwood')
        p.obj(rect(w * 0.9, h_ * 0.7, k(p, 2, 4), h_ * 0.14), 'darkwood')
        p.obj(rect(w * 0.6, h_ * 0.55, w * 0.14, h_ * 0.07), 'iron')
        p.fill(rect(w * 0.62, h_ * 0.56, w * 0.06, h_ * 0.03), 'A')
        p.obj(rect(w * 0.76, h_ * 0.5, w * 0.16, h_ * 0.12), ('B', 'B', 'K'))
        # the brush, held at a slant, its tip wet with ink
        p.obj(capsule((w * 0.72, h_ * 0.12), (w * 0.86, h_ * 0.44), k(p, 0.8, 1.6)), 'wood')
        p.obj(poly([(w * 0.84, h_ * 0.42), (w * 0.89, h_ * 0.4), (w * 0.9, h_ * 0.5)]), ('M', 'X', 'A'))
        p.obj(ellipse(w * 0.74, h_ * 0.16, w * 0.05, h_ * 0.08), ('Q', 'Q', 'H'))

    def change(p):
        w, h_, big = p.w, p.h, p.big
        interior(p)
        p.obj(rect(-1, h_ * 0.74, w + 2, h_ * 0.28), 'wood')
        if big:
            p.hatch(rect(0, h_ * 0.8, w, h_ * 0.2), 'J', step=6, slope=0)
        # an abacus, upright, beads in two decks
        ax, ay, aw, ah = w * 0.06, h_ * 0.14, w * 0.46, h_ * 0.6
        p.obj(rect(ax, ay, aw, ah), 'darkwood')
        p.obj(rect(ax + k(p, 2, 3), ay + k(p, 2, 3), aw - k(p, 4, 6), ah - k(p, 4, 6)), ('J', 'J', 'J'), outline=False)
        p.fill(rect(ax, ay + ah * 0.34, aw, k(p, 1, 2)), 'I')
        rods = 5 if not big else 7
        for i in range(rods):
            x = ax + aw * (i + 0.7) / (rods + 0.4)
            p.line((x, ay + 2), (x, ay + ah - 3), 'P')
            up = (i * 3) % 4
            for j in range(1 if not big else 2):
                yy = ay + ah * (0.14 if (i % 2) else 0.24) + j * 0
                p.obj(ellipse(x, yy + (0 if j == 0 else 0), k(p, 1.4, 3), k(p, 1, 2)), ('H', 'I', 'J'), outline=big)
            for j in range(2 if not big else 4):
                yy = ay + ah * (0.52 + 0.1 * j + (0.06 if up > 1 and j else 0))
                p.obj(ellipse(x, yy, k(p, 1.4, 3), k(p, 1, 2)), ('H', 'I', 'J'), outline=big)
        # a string of coins and a tied slip of credit on the counter
        for i in range(4 if not big else 6):
            coin(p, w * (0.6 + 0.06 * i), h_ * (0.68 - 0.04 * (i % 2)), k(p, 2.2, 4.2), holed=True)
        slip = poly([(w * 0.66, h_ * 0.24), (w * 0.86, h_ * 0.2), (w * 0.9, h_ * 0.5), (w * 0.7, h_ * 0.54)])
        p.obj(slip, 'paper')
        p.obj(disc(w * 0.82, h_ * 0.42, k(p, 1.5, 3.5)), ('Q', 'S', 'T'), outline=big)
        if big:
            for kk in range(3):
                p.line((w * 0.7, h_ * (0.28 + 0.05 * kk)), (w * 0.82, h_ * (0.26 + 0.05 * kk)), 'M')
        # an arrow from the coins up to the slip: the swap
        p.line((w * 0.62, h_ * 0.58), (w * 0.66, h_ * 0.46), 'S', k(p, 1, 2))
        p.set(w * 0.66, h_ * 0.44, 'S')

    def craftsman(p):
        w, h_, big = p.w, p.h, p.big
        interior(p)
        p.obj(rect(-1, h_ * 0.8, w + 2, h_ * 0.22), ('H', 'H', 'I'))
        # the potter's wheel with a tall pot on it
        p.obj(ellipse(w * 0.42, h_ * 0.8, w * 0.28, h_ * 0.08), 'darkwood')
        p.obj(rect(w * 0.38, h_ * 0.84, w * 0.08, h_ * 0.16), 'darkwood')
        pot = union(ellipse(w * 0.42, h_ * 0.58, w * 0.15, h_ * 0.18), rect(w * 0.37, h_ * 0.28, w * 0.1, h_ * 0.2),
                    ellipse(w * 0.42, h_ * 0.29, w * 0.08, h_ * 0.04))
        p.obj(pot, 'copper')
        if big:
            for yy in (0.48, 0.56, 0.64):
                p.line((w * 0.3, h_ * yy), (w * 0.54, h_ * yy), 'R')
        p.fill(ellipse(w * 0.42, h_ * 0.29, w * 0.05, h_ * 0.02), 'J')
        # two hands cupping it from the sides, sleeves coming in from the frame edges
        for side in (-1, 1):
            p.obj(capsule((w * (0.42 + side * 0.5), h_ * 0.5), (w * (0.42 + side * 0.22), h_ * 0.56), k(p, 2.0, 4.5)), ('U', 'V', 'W'))
            p.obj(ellipse(w * (0.42 + side * 0.16), h_ * 0.56, k(p, 1.6, 3.6), k(p, 2.2, 5)), ('Q', 'Q', 'H'))
        # finished bowls on a shelf behind
        p.obj(rect(w * 0.66, h_ * 0.3, w * 0.34, k(p, 1, 2)), 'wood')
        for i, mat in enumerate(('water', 'copper', 'leaf')):
            bowl = minus(ellipse(w * (0.73 + 0.1 * i), h_ * 0.27, w * 0.045, h_ * 0.09), rect(0, 0, w, h_ * 0.27))
            p.obj(union(bowl, rect(w * (0.73 + 0.1 * i) - w * 0.045, h_ * 0.25, w * 0.09, 1)), mat)

    def daimyo(p):
        w, h_, big = p.w, p.h, p.big
        p.band(0, h_, 'J')
        # two banners with a crest of three dots in a ring (my own mark)
        for fx in (0.14, 0.86):
            p.obj(rect(w * fx - 0.5, 0, k(p, 1, 2), h_ * 0.8), 'darkwood')
            p.obj(rect(w * fx - w * 0.07, h_ * 0.06, w * 0.14, h_ * 0.56), ('B', 'B', 'K'))
            cx, cy = w * fx, h_ * 0.3
            p.fill(minus(disc(cx, cy, k(p, 3, 6)), disc(cx, cy, k(p, 2, 4.6))), 'A')
            for a in (90, 210, 330):
                p.fill(disc(cx + math.cos(math.radians(a)) * k(p, 1.0, 2.2), cy - math.sin(math.radians(a)) * k(p, 1.0, 2.2), k(p, 0.6, 1.2)), 'S')
        # the dais
        p.obj(rect(w * 0.18, h_ * 0.84, w * 0.64, h_ * 0.2), ('H', 'I', 'J'))
        p.obj(rect(w * 0.24, h_ * 0.76, w * 0.52, h_ * 0.09), ('B', 'K', 'L'))
        # the lord, seated: broad winged shoulders, a dark robe, a raised war fan
        cx = w * 0.5
        robe = poly([(cx - w * 0.22, h_ * 0.78), (cx - w * 0.14, h_ * 0.46), (cx + w * 0.14, h_ * 0.46), (cx + w * 0.22, h_ * 0.78)])
        p.obj(robe, ('V', 'W', 'X'))
        wings = poly([(cx - w * 0.24, h_ * 0.38), (cx + w * 0.24, h_ * 0.38), (cx + w * 0.16, h_ * 0.52), (cx - w * 0.16, h_ * 0.52)])
        p.obj(wings, ('Q', 'S', 'T'))
        if big:
            p.line((cx, h_ * 0.52), (cx, h_ * 0.76), 'X')
            for yy in (0.6, 0.7):
                p.line((cx - w * 0.16, h_ * yy), (cx - w * 0.04, h_ * yy), 'V')
        p.obj(disc(cx, h_ * 0.29, k(p, 3, 7)), ('Q', 'Q', 'H'))
        p.obj(poly([(cx - k(p, 3, 7), h_ * 0.26), (cx, h_ * (0.1 if big else 0.08)), (cx + k(p, 3, 7), h_ * 0.26)]), ('M', 'X', 'A'))
        if big:
            p.set(cx - 3, h_ * 0.3, 'A'); p.set(cx + 3, h_ * 0.3, 'A')
            p.line((cx - 2, h_ * 0.36), (cx + 2, h_ * 0.36), 'J')
        # the fan: a round leaf on a short handle, held out to the right
        p.obj(capsule((cx + w * 0.16, h_ * 0.56), (cx + w * 0.26, h_ * 0.34), k(p, 0.8, 1.6)), 'darkwood')
        p.obj(disc(cx + w * 0.28, h_ * 0.28, k(p, 3, 7)), 'gold')
        p.fill(disc(cx + w * 0.28, h_ * 0.28, k(p, 1, 2.5)), 'S')

    def fishmonger(p):
        w, h_, big = p.w, p.h, p.big
        sky(p, int(h_ * 0.5))
        # the stall: a dark awning cloth (noren) with three slits
        p.obj(rect(-1, -1, w + 2, h_ * 0.22), ('V', 'W', 'X'))
        for f in (0.25, 0.5, 0.75):
            p.line((w * f, h_ * 0.08), (w * f, h_ * 0.21), 'X')
        if big:
            p.obj(disc(w * 0.5 - 12, h_ * 0.1, 3), ('B', 'B', 'K'), outline=False)
        # the counter and a long board with one big fish and a knife
        p.obj(rect(-1, h_ * 0.62, w + 2, h_ * 0.4), 'wood')
        if big:
            p.hatch(rect(0, h_ * 0.7, w, h_ * 0.3), 'J', step=5, slope=0)
        p.obj(rect(w * 0.08, h_ * 0.52, w * 0.7, h_ * 0.12), ('H', 'H', 'I'))
        body = ellipse(w * 0.4, h_ * 0.43, w * 0.26, h_ * 0.13)
        p.obj(body, 'silver')
        p.fill([(x, y) for x, y in body if y < h_ * 0.4], 'L')
        p.obj(poly([(w * 0.64, h_ * 0.43), (w * 0.76, h_ * 0.3), (w * 0.74, h_ * 0.43), (w * 0.76, h_ * 0.56)]), 'silver')
        p.set(w * 0.2, h_ * 0.41, 'A')
        if big:
            p.set(w * 0.2 + 1, h_ * 0.41, 'A')
            for xx in range(int(w * 0.28), int(w * 0.58), 5):
                p.line((xx, h_ * 0.4), (xx + 2, h_ * 0.46), 'L')
            p.line((w * 0.26, h_ * 0.36), (w * 0.24, h_ * 0.48), 'S')
        p.obj(rect(w * 0.82, h_ * 0.5, w * 0.03, h_ * 0.1), 'darkwood')
        p.obj(poly([(w * 0.8, h_ * 0.5), (w * 0.86, h_ * 0.5), (w * 0.84, h_ * 0.14)]), ('B', 'K', 'L'))
        # a coin on the counter: +1
        coin(p, w * 0.9, h_ * 0.74, k(p, 2.5, 5), holed=True)

    def gold_mine(p):
        w, h_, big = p.w, p.h, p.big
        sky(p, int(h_ * 0.5))
        cliff = poly([(-1, h_ * 0.18), (w * 0.3, h_ * 0.08), (w * 0.62, h_ * 0.16), (w * 0.8, h_ * 0.34), (w + 1, h_ * 0.4), (w + 1, h_ + 1), (-1, h_ + 1)])
        p.obj(cliff, 'stone')
        if big:
            p.hatch(cliff, 'L', step=6)
        # the dark adit with timber posts
        p.obj(rect(w * 0.12, h_ * 0.38, w * 0.3, h_ * 0.62), ('X', 'X', 'A'))
        p.obj(rect(w * 0.1, h_ * 0.34, w * 0.34, h_ * 0.08), 'wood')
        p.obj(rect(w * 0.1, h_ * 0.42, k(p, 2, 4), h_ * 0.6), 'wood')
        p.obj(rect(w * 0.44 - k(p, 2, 4), h_ * 0.42, k(p, 2, 4), h_ * 0.6), 'wood')
        # veins of gold running through the rock
        for a, b in (((0.5, 0.3), (0.66, 0.42)), ((0.66, 0.42), (0.74, 0.38)), ((0.6, 0.6), (0.82, 0.54)), ((0.82, 0.54), (0.96, 0.66)), ((0.54, 0.78), (0.7, 0.86))):
            p.line((w * a[0], h_ * a[1]), (w * b[0], h_ * b[1]), 'O', k(p, 1, 2))
        for x, y in ((0.66, 0.42), (0.82, 0.54), (0.7, 0.86)):
            p.obj(disc(w * x, h_ * y, k(p, 1.2, 2.6)), 'gold', outline=big)
        # a basket of nuggets and the pick leaning on it
        p.obj(poly([(w * 0.5, h_ * 0.74), (w * 0.72, h_ * 0.74), (w * 0.68, h_ * 1.0), (w * 0.54, h_ * 1.0)]), 'straw')
        for i in range(3 if not big else 5):
            p.obj(disc(w * (0.54 + 0.035 * i), h_ * (0.72 - 0.02 * (i % 2)), k(p, 1.5, 3)), 'gold')
        p.obj(capsule((w * 0.76, h_ * 1.0), (w * 0.86, h_ * 0.62), k(p, 0.7, 1.4)), 'wood')
        p.obj(poly([(w * 0.78, h_ * 0.58), (w * 0.86, h_ * 0.6), (w * 0.95, h_ * 0.7), (w * 0.88, h_ * 0.64)]), 'iron')

    def imperial_envoy(p):
        w, h_, big = p.w, p.h, p.big
        dawn_sky(p, int(h_ * 0.62))
        mountain(p, w * 0.78, h_ * 0.62, w * 0.3, h_ * 0.12)
        hills(p, int(h_ * 0.62))
        p.obj(rect(-1, h_ * 0.78, w + 2, h_ * 0.24), 'straw')
        # the envoy walking, carrying a lacquered box on a pole over the shoulder, a tall banner behind
        cx = w * 0.4
        p.obj(rect(cx - w * 0.14, h_ * 0.04, k(p, 1, 2), h_ * 0.76), 'darkwood')
        p.obj(poly([(cx - w * 0.14 + 1, h_ * 0.06), (cx - w * 0.02, h_ * 0.06), (cx - w * 0.02, h_ * 0.42), (cx - w * 0.14 + 1, h_ * 0.42)]), 'red')
        if big:
            p.obj(disc(cx - w * 0.08, h_ * 0.2, 3), 'gold')
        person(p, cx + w * 0.04, h_ * 0.9, h_ * 0.6, robe=('U', 'V', 'W'), hat='tall', sash='O')
        p.obj(capsule((cx - w * 0.06, h_ * 0.46), (cx + w * 0.36, h_ * 0.38), k(p, 0.7, 1.2)), 'wood')
        box = rect(cx + w * 0.22, h_ * 0.4, w * 0.14, h_ * 0.16)
        p.obj(box, ('Q', 'S', 'T'))
        p.line((cx + w * 0.29, h_ * 0.4), (cx + w * 0.29, h_ * 0.56), 'O')
        if big:
            p.line((cx + w * 0.22, h_ * 0.47), (cx + w * 0.36, h_ * 0.47), 'O')
            p.obj(disc(cx + w * 0.29, h_ * 0.47, 1.5), 'gold', outline=False)

    def kitsune(p):
        w, h_, big = p.w, p.h, p.big
        dusk_sky(p, h_)
        p.obj(rect(-1, h_ * 0.84, w + 2, h_ * 0.2), 'dusk')
        # foxfire: blue wisps floating
        for x, y, r in ((0.12, 0.3, 0.05), (0.24, 0.14, 0.035), (0.88, 0.22, 0.045), (0.92, 0.56, 0.03)):
            p.obj(ellipse(w * x, h_ * y, max(1.2, w * r), max(1.5, w * r * 1.3)), ('U', 'U', 'V'), outline=False)
            if big:
                p.obj(poly([(w * x - 2, h_ * y), (w * x, h_ * y - w * r * 2.6), (w * x + 2, h_ * y)]), ('U', 'U', 'V'), outline=False)
        # the fox: white, sitting, ears up, two great tails curling behind
        cx = w * 0.46
        for i, (tx, ty) in enumerate(((0.72, 0.12), (0.84, 0.36))):
            tail = capsule((cx + w * 0.08, h_ * 0.76), (w * tx, h_ * ty), k(p, 3.2, 7.5))
            p.obj(tail, ('B', 'K', 'L'))
            # the tip of each tail burns like foxfire: a flame of copper light and red
            tip = poly([(w * tx - k(p, 3, 7), h_ * ty + k(p, 2, 4)), (w * tx + k(p, 1, 2), h_ * ty - k(p, 5, 11)), (w * tx + k(p, 3, 7), h_ * ty + k(p, 2, 4))])
            p.obj(tip, ('N', 'Q', 'S'))
        body = union(ellipse(cx, h_ * 0.68, w * 0.12, h_ * 0.22), rect(cx - w * 0.1, h_ * 0.8, w * 0.2, h_ * 0.06))
        p.obj(body, ('B', 'B', 'K'))
        head = union(ellipse(cx, h_ * 0.38, w * 0.1, h_ * 0.14), poly([(cx - w * 0.02, h_ * 0.4), (cx - w * 0.17, h_ * 0.47), (cx - w * 0.02, h_ * 0.5)]))
        p.obj(head, ('B', 'B', 'K'))
        for side in (-1, 1):
            p.obj(poly([(cx + side * w * 0.03, h_ * 0.3), (cx + side * w * 0.09, h_ * (0.06 if big else 0.04)), (cx + side * w * 0.1, h_ * 0.32)]), ('B', 'B', 'K'))
            if big:
                p.line((cx + side * w * 0.07, h_ * 0.16), (cx + side * w * 0.08, h_ * 0.26), 'S')
        # red markings on the face (my own): a stripe over each eye
        p.set(cx - w * 0.03, h_ * 0.36, 'S')
        p.set(cx + w * 0.04, h_ * 0.36, 'S')
        if big:
            p.line((cx - w * 0.05, h_ * 0.33), (cx - w * 0.02, h_ * 0.36), 'S')
            p.line((cx + w * 0.06, h_ * 0.33), (cx + w * 0.03, h_ * 0.36), 'S')
            p.set(cx - w * 0.165, h_ * 0.47, 'A')
            p.line((cx - w * 0.02, h_ * 0.56), (cx - w * 0.02, h_ * 0.86), 'K')
        p.set(cx - w * 0.165, h_ * 0.47, 'A')

    def litter(p):
        w, h_, big = p.w, p.h, p.big
        sky(p, int(h_ * 0.62))
        hills(p, int(h_ * 0.62))
        p.obj(rect(-1, h_ * 0.84, w + 2, h_ * 0.2), 'straw')
        # the two long poles
        p.obj(rect(-1, h_ * 0.44, w + 2, k(p, 1.5, 3)), 'darkwood')
        # the chair: a box with a curved roof and a red curtain window
        bx, bw = w * 0.32, w * 0.36
        p.obj(rect(bx, h_ * 0.28, bw, h_ * 0.42), ('H', 'I', 'J'))
        if big:
            p.hatch(rect(bx + 1, h_ * 0.3, bw - 2, h_ * 0.38), 'J', step=6, slope=0)
        p.obj(rect(bx + bw * 0.25, h_ * 0.36, bw * 0.5, h_ * 0.24), ('Q', 'S', 'T'))
        if big:
            for xx in range(int(bx + bw * 0.25) + 3, int(bx + bw * 0.75), 4):
                p.line((xx, h_ * 0.37), (xx, h_ * 0.59), 'T')
        roof(p, bx - w * 0.02, bx + bw + w * 0.02, h_ * 0.28, h_ * 0.14, 'darkwood')
        p.obj(disc(bx + bw / 2, h_ * 0.1, k(p, 1.5, 3)), 'gold')
        # the bearers at either end (small, so the chair leads)
        for fx in (0.12, 0.86):
            person(p, w * fx, h_ * 0.92, h_ * 0.54, robe=('B', 'K', 'L'), hat='straw')

    def mountain_shrine(p):
        w, h_, big = p.w, p.h, p.big
        sky(p, h_)
        mountain(p, w * 0.5, h_ * 0.9, w * 0.62, h_ * 0.04)
        # a path of steps up to a small shrine and its gate
        steps = poly([(w * 0.44, h_), (w * 0.56, h_), (w * 0.53, h_ * 0.58), (w * 0.47, h_ * 0.58)])
        p.obj(steps, ('K', 'K', 'L'))
        for yy in range(int(h_ * 0.6), h_, k(p, 3, 4)):
            p.line((w * 0.44, yy), (w * 0.56, yy), 'M')
        p.obj(rect(w * 0.42, h_ * 0.42, w * 0.16, h_ * 0.16), ('H', 'I', 'J'))
        roof(p, w * 0.4, w * 0.6, h_ * 0.42, h_ * 0.1, 'iron')
        # the gate: two posts and two crossbars, lacquer red, in front of the shrine
        for fx in (0.33, 0.67):
            p.obj(rect(w * fx - k(p, 1, 2), h_ * 0.34, k(p, 2, 4), h_ * 0.5), 'red')
        p.obj(poly([(w * 0.28, h_ * 0.3), (w * 0.72, h_ * 0.3), (w * 0.7, h_ * 0.36), (w * 0.3, h_ * 0.36)]), 'red')
        p.obj(rect(w * 0.32, h_ * 0.4, w * 0.36, k(p, 1, 2)), 'red', outline=big)
        if big:
            p.fill(rect(w * 0.27, h_ * 0.28, w * 0.46, 2), 'A')
            for x, y in ((0.18, 0.6), (0.82, 0.66), (0.12, 0.8), (0.9, 0.84)):
                p.obj(poly([(w * x - 4, h_ * y + 6), (w * x, h_ * y - 6), (w * x + 4, h_ * y + 6)]), 'leaf')

    def ninja(p):
        w, h_, big = p.w, p.h, p.big
        dusk_sky(p, h_)
        p.obj(disc(w * 0.66, h_ * 0.38, h_ * 0.3), ('N', 'N', 'O'), outline=False)
        if big:
            for x, y in ((60, 18), (80, 26), (70, 34)):
                p.obj(disc(x, y, 2), ('O', 'O', 'O'), outline=False)
        # tiled rooftops below
        r1 = poly([(-1, h_ * 0.78), (w * 0.4, h_ * 0.7), (w * 0.62, h_ * 0.86), (w * 0.62, h_ + 1), (-1, h_ + 1)])
        p.obj(r1, ('M', 'X', 'A'))
        r2 = poly([(w * 0.58, h_ * 0.9), (w * 0.86, h_ * 0.8), (w + 1, h_ * 0.86), (w + 1, h_ + 1), (w * 0.58, h_ + 1)])
        p.obj(r2, ('M', 'X', 'A'))
        if big:
            for x in range(4, int(w * 0.6), 5):
                p.line((x, h_ * 0.79), (x + 3, h_), 'M')
        # the leaping figure, a black silhouette against the moon, a blade on the back
        cx, cy = w * 0.62, h_ * 0.4
        body = poly([(cx - w * 0.1, cy + h_ * 0.08), (cx - w * 0.02, cy - h_ * 0.1), (cx + w * 0.06, cy - h_ * 0.06), (cx + w * 0.02, cy + h_ * 0.1)])
        p.obj(body, ('X', 'X', 'A'))
        p.obj(disc(cx + w * 0.02, cy - h_ * 0.17, k(p, 2.2, 5)), ('X', 'X', 'A'))
        p.fill(rect(cx - w * 0.005, cy - h_ * 0.18, k(p, 2, 5), 1), 'B')
        for a, b in (((cx - w * 0.06, cy + h_ * 0.08), (cx - w * 0.2, cy + h_ * 0.22)), ((cx, cy + h_ * 0.08), (cx + w * 0.1, cy + h_ * 0.24)),
                     ((cx - w * 0.04, cy - h_ * 0.06), (cx - w * 0.16, cy - h_ * 0.12)), ((cx + w * 0.04, cy - h_ * 0.04), (cx + w * 0.16, cy + h_ * 0.02))):
            p.obj(capsule(a, b, k(p, 1.0, 2.2)), ('X', 'X', 'A'))
        p.line((cx - w * 0.08, cy - h_ * 0.16), (cx + w * 0.06, cy + h_ * 0.06), 'L')
        p.obj(capsule((w * 0.82, h_ * 0.2), (w * 0.86, h_ * 0.16), k(p, 0.6, 1)), ('K', 'L', 'M'))

    def poet(p):
        w, h_, big = p.w, p.h, p.big
        dusk_sky(p, h_)
        p.obj(minus(disc(w * 0.8, h_ * 0.24, k(p, 5, 11)), disc(w * 0.84, h_ * 0.2, k(p, 4.5, 10))), ('N', 'N', 'O'), outline=False)
        # a plum branch across the picture, with blossoms
        br = [(-2, h_ * 0.2), (w * 0.2, h_ * 0.26), (w * 0.4, h_ * 0.2), (w * 0.56, h_ * 0.32), (w * 0.7, h_ * 0.3)]
        for a, b in zip(br, br[1:]):
            p.obj(capsule(a, b, k(p, 1.0, 2.0)), 'darkwood')
        p.obj(capsule((w * 0.2, h_ * 0.26), (w * 0.26, h_ * 0.08), k(p, 0.6, 1.2)), 'darkwood')
        for x, y in ((0.08, 0.18), (0.26, 0.08), (0.3, 0.3), (0.46, 0.18), (0.6, 0.38), (0.68, 0.24)):
            blossom(p, w * x, h_ * y)
        # three paper strips of verse hung from it, one large in front
        for x, y, hh, mat in ((0.34, 0.24, 0.4, ('B', 'B', 'K')), (0.52, 0.3, 0.52, ('N', 'N', 'O')), (0.16, 0.24, 0.34, ('C', 'C', 'D'))):
            p.line((w * x, h_ * y), (w * x, h_ * y + 2), 'A')
            strip = rect(w * x - w * 0.05, h_ * y + 2, w * 0.1, h_ * hh)
            p.obj(strip, mat)
            if big:
                for j in range(int(h_ * hh / 6)):
                    yy = h_ * y + 5 + j * 6
                    p.line((w * x - 1, yy), (w * x + 1, yy + (2 if j % 2 else 0)), 'A')
                    p.set(w * x + (2 if j % 3 else -2), yy + 3, 'A')
            else:
                for yy in range(int(h_ * y) + 4, int(h_ * (y + hh)), 3):
                    p.set(w * x, yy, 'A')
        # the ink pot and brush on the ground
        p.obj(rect(-1, h_ * 0.88, w + 2, h_ * 0.14), 'dusk')
        p.obj(ellipse(w * 0.84, h_ * 0.86, w * 0.06, h_ * 0.06), 'iron')
        p.obj(capsule((w * 0.74, h_ * 0.9), (w * 0.92, h_ * 0.7), k(p, 0.6, 1.2)), 'wood')

    def rice(p):
        w, h_, big = p.w, p.h, p.big
        p.band(0, h_, 'T')
        p.obj(poly([(0, h_ * 0.7), (w, h_ * 0.58), (w, h_), (0, h_)]), ('T', 'X', 'X'), outline=False, light=False)
        # three straw bales in a pyramid, and a sheaf of rice standing beside
        rw, rh = w * 0.18, h_ * 0.16
        for cx, cy in ((0.3, 0.74), (0.62, 0.74), (0.46, 0.46)):
            bale(p, w * cx, h_ * cy, rw, rh)
        # the sheaf: stalks bound in the middle, heavy gold heads bending
        sx = w * 0.86
        for i in range(-2, 3):
            p.line((sx + i * k(p, 0.6, 1.4), h_ * 0.92), (sx + i * k(p, 1.2, 3), h_ * 0.3), 'O')
        p.fill(rect(sx - k(p, 2, 4), h_ * 0.6, k(p, 4, 8), k(p, 1, 2)), 'J')
        for i in range(-2, 3):
            hx, hy = sx + i * k(p, 1.2, 3), h_ * 0.3
            p.obj(ellipse(hx + k(p, 0.5, 2), hy - k(p, 1, 2), k(p, 1, 1.6), k(p, 2, 4)), ('N', 'O', 'P'), outline=big)
        if big:
            for x, y in ((18, 12), (50, 8), (92, 14)):
                p.set(x, y, 'N'); p.set(x - 1, y, 'O'); p.set(x + 1, y, 'O'); p.set(x, y - 1, 'O'); p.set(x, y + 1, 'O')

    def rice_broker(p):
        w, h_, big = p.w, p.h, p.big
        interior(p)
        p.obj(rect(-1, h_ * 0.66, w + 2, h_ * 0.36), 'wood')
        if big:
            p.hatch(rect(0, h_ * 0.72, w, h_ * 0.28), 'J', step=6, slope=0)
        # bales stacked on the left
        for cx, cy in ((0.14, 0.56), (0.32, 0.56), (0.23, 0.3)):
            bale(p, w * cx, h_ * cy, w * 0.1, h_ * 0.12)
        # a square measuring box heaped with rice, and a scoop
        p.obj(poly([(w * 0.46, h_ * 0.46), (w * 0.66, h_ * 0.46), (w * 0.64, h_ * 0.7), (w * 0.48, h_ * 0.7)]), 'wood')
        p.obj(ellipse(w * 0.56, h_ * 0.46, w * 0.1, h_ * 0.08), ('B', 'B', 'K'))
        if big:
            for x, y in ((58, 31), (63, 30), (66, 33), (61, 34)):
                p.set(x, y, 'K')
        # a tally and coins on the counter: card in, cards out
        p.obj(rect(w * 0.72, h_ * 0.5, w * 0.2, h_ * 0.16), 'paper')
        if big:
            for kk in range(3):
                p.line((w * 0.75, h_ * (0.54 + 0.035 * kk)), (w * 0.88, h_ * (0.54 + 0.035 * kk)), 'M')
        for i in range(3):
            coin(p, w * (0.76 + 0.07 * i), h_ * (0.76 + 0.03 * (i % 2)), k(p, 2, 4), holed=True)

    def river_shrine(p):
        w, h_, big = p.w, p.h, p.big
        sky(p, int(h_ * 0.5))
        hills(p, int(h_ * 0.5), mat='farleaf', bumps=((0.15, 0.25), (0.85, 0.3)))
        water(p, h_ * 0.62)
        # a small shrine on stilts at the bank, and a gate standing in the water
        p.obj(rect(w * 0.05, h_ * 0.36, w * 0.28, h_ * 0.2), ('H', 'I', 'J'))
        roof(p, w * 0.03, w * 0.35, h_ * 0.36, h_ * 0.12, 'iron')
        for fx in (0.08, 0.18, 0.28):
            p.obj(rect(w * fx, h_ * 0.56, k(p, 1, 2), h_ * 0.18), 'darkwood')
        gx = w * 0.66
        for fx in (-0.1, 0.1):
            p.obj(rect(gx + w * fx - k(p, 1, 2), h_ * 0.26, k(p, 2, 4), h_ * 0.5), 'red')
        p.obj(poly([(gx - w * 0.16, h_ * 0.22), (gx + w * 0.16, h_ * 0.22), (gx + w * 0.14, h_ * 0.28), (gx - w * 0.14, h_ * 0.28)]), 'red')
        p.obj(rect(gx - w * 0.11, h_ * 0.33, w * 0.22, k(p, 1, 2)), 'red', outline=big)
        # its reflection, broken by the ripples
        for fx in (-0.1, 0.1):
            for yy in range(int(h_ * 0.78), int(h_ * 0.98), 2):
                p.set(gx + w * fx, yy, 'T')
                if big:
                    p.set(gx + w * fx + 1, yy, 'T')

    def riverboat(p):
        w, h_, big = p.w, p.h, p.big
        sky(p, int(h_ * 0.46))
        hills(p, int(h_ * 0.46), bumps=((0.3, 0.3), (0.8, 0.2)))
        water(p, h_ * 0.58)
        # the flat boat with a roofed cabin, a boatman poling at the stern
        hull = poly([(w * 0.08, h_ * 0.66), (w * 0.9, h_ * 0.66), (w * 0.8, h_ * 0.8), (w * 0.16, h_ * 0.8)])
        p.obj(hull, 'wood')
        p.obj(rect(w * 0.36, h_ * 0.46, w * 0.26, h_ * 0.2), ('B', 'K', 'L'))
        roof(p, w * 0.33, w * 0.65, h_ * 0.46, h_ * 0.1, 'straw')
        # the crate set aside for next turn, on the bow, tied with a red cord
        p.obj(rect(w * 0.14, h_ * 0.52, w * 0.12, h_ * 0.14), ('H', 'I', 'J'))
        p.line((w * 0.2, h_ * 0.52), (w * 0.2, h_ * 0.65), 'S')
        p.line((w * 0.14, h_ * 0.58), (w * 0.26, h_ * 0.58), 'S')
        person(p, w * 0.76, h_ * 0.66, h_ * 0.36, robe=('B', 'K', 'L'), hat='straw')
        p.obj(capsule((w * 0.68, h_ * 0.95), (w * 0.86, h_ * 0.16), k(p, 0.5, 1.0)), 'wood')

    def ronin(p):
        w, h_, big = p.w, p.h, p.big
        dawn_sky(p, int(h_ * 0.7))
        p.obj(rect(-1, h_ * 0.7, w + 2, h_ * 0.32), 'straw')
        # a lone tree bent by the wind
        p.obj(capsule((w * 0.84, h_ * 0.72), (w * 0.78, h_ * 0.3), k(p, 0.8, 1.6)), 'darkwood')
        for x, y in ((0.7, 0.26), (0.78, 0.2), (0.88, 0.26)):
            p.obj(ellipse(w * x, h_ * y, w * 0.06, h_ * 0.06), 'leaf')
        # grass blades blowing
        if big:
            for x in range(4, w, 9):
                p.line((x, h_ * 0.72), (x + 3, h_ * 0.62), 'P')
        # the swordsman: a wide straw hat over the face, a dark coat, the hilt over the hip, the coat blowing
        cx = w * 0.4
        coat = poly([(cx - w * 0.06, h_ * 0.34), (cx + w * 0.06, h_ * 0.34), (cx + w * 0.11, h_ * 0.86), (cx - w * 0.2, h_ * 0.82), (cx - w * 0.1, h_ * 0.62)])
        p.obj(coat, ('M', 'X', 'A'))
        p.obj(rect(cx - w * 0.05, h_ * 0.86, k(p, 1.5, 3), h_ * 0.1), ('M', 'X', 'A'))
        p.obj(rect(cx + w * 0.02, h_ * 0.86, k(p, 1.5, 3), h_ * 0.1), ('M', 'X', 'A'))
        p.obj(capsule((cx - w * 0.12, h_ * 0.56), (cx + w * 0.16, h_ * 0.46), k(p, 0.6, 1.3)), ('L', 'M', 'X'))
        p.fill(rect(cx + w * 0.1, h_ * 0.46, k(p, 1, 2), k(p, 2, 4)), 'O')
        p.obj(disc(cx, h_ * 0.3, k(p, 2, 4.5)), ('Q', 'Q', 'H'))
        p.obj(poly([(cx - w * 0.13, h_ * 0.3), (cx, h_ * 0.12), (cx + w * 0.13, h_ * 0.3)]), 'straw')

    def root_cellar(p):
        w, h_, big = p.w, p.h, p.big
        sky(p, int(h_ * 0.3))
        mound = ellipse(w * 0.5, h_ * 0.9, w * 0.62, h_ * 0.7)
        p.obj(mound, 'leaf')
        if big:
            p.hatch(mound, 'F', step=5, where=lambda x, y: y > h_ * 0.4)
        # the cellar door: a dark opening framed in timber, set into the bank
        p.obj(rect(w * 0.3, h_ * 0.4, w * 0.4, h_ * 0.62), 'wood')
        p.obj(rect(w * 0.34, h_ * 0.46, w * 0.32, h_ * 0.56), ('X', 'X', 'A'))
        # long white radishes and roots hanging in a row from the lintel
        for i in range(3 if not big else 5):
            x = w * (0.38 + 0.24 * i / (2 if not big else 4))
            p.obj(capsule((x, h_ * 0.5), (x + 1, h_ * (0.78 - 0.04 * (i % 2))), k(p, 1.0, 2.4)), ('B', 'B', 'K'))
            p.obj(ellipse(x, h_ * 0.48, k(p, 1.5, 3), k(p, 1.5, 3)), 'leaf', outline=big)
        # baskets of roots at the door
        for cx, mat in ((0.16, 'copper'), (0.84, 'gold')):
            p.obj(poly([(w * (cx - 0.1), h_ * 0.78), (w * (cx + 0.1), h_ * 0.78), (w * (cx + 0.08), h_ * 0.98), (w * (cx - 0.08), h_ * 0.98)]), 'straw')
            for j in range(3):
                p.obj(disc(w * (cx - 0.05 + 0.05 * j), h_ * 0.76, k(p, 1.4, 3)), mat, outline=big)

    def rustic_village(p):
        w, h_, big = p.w, p.h, p.big
        sky(p, int(h_ * 0.5))
        hills(p, int(h_ * 0.5), bumps=((0.2, 0.3), (0.75, 0.25)))
        # a paddy field in the front, water with rows of shoots
        water(p, h_ * 0.78, ripple=False)
        for yy in range(int(h_ * 0.8), h_, k(p, 3, 4)):
            for x in range((yy * 3) % 6, w, k(p, 4, 6)):
                p.set(x, yy, 'F')
        # two steep thatched farmhouses
        for x0, bw in ((0.06, 0.34), (0.52, 0.4)):
            p.obj(rect(w * x0, h_ * 0.5, w * bw, h_ * 0.28), ('B', 'K', 'L'))
            p.obj(rect(w * (x0 + bw * 0.4), h_ * 0.58, w * bw * 0.2, h_ * 0.2), 'darkwood')
            thatch = poly([(w * (x0 - 0.04), h_ * 0.52), (w * (x0 + bw * 0.5), h_ * 0.08), (w * (x0 + bw + 0.04), h_ * 0.52)])
            p.obj(thatch, 'straw')
            if big:
                p.hatch(thatch, 'P', step=4, slope=-1)
                p.fill(rect(w * (x0 + bw * 0.5) - 3, h_ * 0.12, 7, 2), 'J')
        # a small water wheel at the right house
        cx, cy, r = w * 0.94, h_ * 0.72, k(p, 4, 8)
        p.obj(disc(cx, cy, r), 'wood')
        p.fill(disc(cx, cy, r * 0.45), 'J')
        if big:
            for a in range(0, 360, 45):
                p.line((cx, cy), (cx + math.cos(math.radians(a)) * r, cy + math.sin(math.radians(a)) * r), 'J')

    def samurai(p):
        w, h_, big = p.w, p.h, p.big
        interior(p)
        p.obj(rect(-1, h_ * 0.86, w + 2, h_ * 0.16), ('H', 'H', 'I'))
        # a suit of armour on its stand: laced plates, wide shoulder guards, a helmet with a crest of my own
        cx = w * 0.46
        p.obj(rect(cx - w * 0.2, h_ * 0.82, w * 0.4, h_ * 0.06), 'darkwood')
        skirt = poly([(cx - w * 0.14, h_ * 0.58), (cx + w * 0.14, h_ * 0.58), (cx + w * 0.18, h_ * 0.82), (cx - w * 0.18, h_ * 0.82)])
        p.obj(skirt, ('V', 'W', 'X'))
        torso = rect(cx - w * 0.12, h_ * 0.34, w * 0.24, h_ * 0.26)
        p.obj(torso, ('V', 'W', 'X'))
        for sx in (-1, 1):
            p.obj(poly([(cx + sx * w * 0.1, h_ * 0.32), (cx + sx * w * 0.26, h_ * 0.36), (cx + sx * w * 0.24, h_ * 0.56), (cx + sx * w * 0.1, h_ * 0.5)]), ('V', 'W', 'X'))
        # the red lacing across every plate
        for yy in ([0.4, 0.48, 0.54, 0.64, 0.72] if big else [0.44, 0.66]):
            p.line((cx - w * 0.14, h_ * yy), (cx + w * 0.14, h_ * yy), 'S')
        if big:
            for sx in (-1, 1):
                for yy in (0.42, 0.48):
                    p.line((cx + sx * w * 0.12, h_ * yy), (cx + sx * w * 0.24, h_ * (yy + 0.03)), 'S')
        # the helmet with neck guard and a gold crest: two short horns and a disc
        p.obj(poly([(cx - w * 0.16, h_ * 0.32), (cx - w * 0.1, h_ * 0.2), (cx + w * 0.1, h_ * 0.2), (cx + w * 0.16, h_ * 0.32)]), ('V', 'W', 'X'))
        p.obj(ellipse(cx, h_ * 0.2, w * 0.1, h_ * 0.1), ('L', 'M', 'X'))
        p.obj(disc(cx, h_ * 0.08, k(p, 1.5, 3)), 'gold')
        for sx in (-1, 1):
            p.obj(capsule((cx + sx * w * 0.03, h_ * 0.1), (cx + sx * w * 0.1, h_ * 0.01), k(p, 0.6, 1.2)), 'gold')
        # the sword on a rack at the side
        p.obj(rect(w * 0.82, h_ * 0.3, k(p, 1, 2), h_ * 0.56), 'darkwood')
        p.obj(capsule((w * 0.74, h_ * 0.4), (w * 0.98, h_ * 0.34), k(p, 0.6, 1.2)), ('M', 'X', 'A'))
        p.fill(rect(w * 0.76, h_ * 0.37, k(p, 1, 2), k(p, 2, 4)), 'O')

    def snake_witch(p):
        w, h_, big = p.w, p.h, p.big
        p.band(0, h_, 'X')
        if big:
            for x, y in ((10, 6), (40, 10), (90, 6), (100, 22), (6, 30)):
                p.set(x, y, 'K')
        p.obj(rect(-1, h_ * 0.86, w + 2, h_ * 0.16), 'dusk')
        # the green fire of the curse in a stone bowl
        p.obj(ellipse(w * 0.78, h_ * 0.78, w * 0.14, h_ * 0.08), 'stone')
        for fx, tall in ((0.72, 0.2), (0.78, 0.3), (0.84, 0.18)):
            p.obj(poly([(w * fx - w * 0.04, h_ * 0.76), (w * fx, h_ * (0.76 - tall)), (w * fx + w * 0.04, h_ * 0.76)]), ('E', 'F', 'G'), outline=False)
        # a crooked staff, and the snake coiled up it, head raised, tongue out
        p.obj(capsule((w * 0.36, h_ * 0.98), (w * 0.4, h_ * 0.1), k(p, 0.8, 1.6)), 'darkwood')
        p.obj(capsule((w * 0.4, h_ * 0.1), (w * 0.46, h_ * 0.04), k(p, 0.8, 1.6)), 'darkwood')
        coil = []
        for i in range(0, 60):
            t = i / 59.0
            y = h_ * (0.9 - 0.64 * t)
            x = w * 0.38 + math.sin(t * math.pi * 3.2) * w * 0.12
            coil.append((x, y))
        for a, b in zip(coil, coil[1:]):
            p.obj(capsule(a, b, k(p, 1.4, 3.0)), ('E', 'F', 'G'), outline=False)
        for a in coil[::3]:
            p.set(a[0], a[1] + k(p, 1, 2), 'G')
        hx, hy = coil[-1]
        p.obj(ellipse(hx + w * 0.04, hy - h_ * 0.02, k(p, 2.5, 5), k(p, 1.6, 3.5)), ('E', 'F', 'G'))
        p.set(hx + w * 0.05, hy - h_ * 0.04, 'S')
        p.line((hx + w * 0.07, hy - h_ * 0.01), (hx + w * 0.1, hy - h_ * 0.01), 'S')
        # a paper charm tied to the staff
        p.obj(rect(w * 0.2, h_ * 0.24, w * 0.08, h_ * 0.22), ('B', 'B', 'K'))
        p.line((w * 0.28, h_ * 0.26), (w * 0.38, h_ * 0.22), 'A')
        if big:
            for yy in range(20, 32, 3):
                p.line((w * 0.22, yy), (w * 0.26, yy), 'T')

    def tanuki(p):
        w, h_, big = p.w, p.h, p.big
        sky(p, int(h_ * 0.6))
        hills(p, int(h_ * 0.6))
        p.obj(rect(-1, h_ * 0.86, w + 2, h_ * 0.16), 'leaf')
        # the raccoon dog: round belly, dark mask, a leaf on the head, a straw hat behind, a flask
        cx = w * 0.46
        p.obj(ellipse(cx, h_ * 0.66, w * 0.17, h_ * 0.26), ('H', 'I', 'J'))
        p.obj(ellipse(cx + w * 0.01, h_ * 0.7, w * 0.11, h_ * 0.17), ('N', 'H', 'I'))
        p.obj(disc(cx, h_ * 0.3, k(p, 5, 11)), ('H', 'I', 'J'))
        for sx in (-1, 1):
            p.obj(disc(cx + sx * w * 0.07, h_ * 0.14, k(p, 1.6, 3.5)), ('I', 'J', 'J'))
        mask = ellipse(cx, h_ * 0.31, w * 0.08, h_ * 0.06)
        p.fill(mask, 'X')
        p.set(cx - w * 0.035, h_ * 0.3, 'B')
        p.set(cx + w * 0.035, h_ * 0.3, 'B')
        p.obj(ellipse(cx, h_ * 0.4, k(p, 2, 4), k(p, 1.4, 3)), ('B', 'K', 'L'))
        p.set(cx, h_ * 0.38, 'A')
        p.obj(poly([(cx - w * 0.04, h_ * 0.06), (cx + w * 0.02, h_ * -0.06), (cx + w * 0.06, h_ * 0.08)]), 'leaf')
        # the sake flask hung on a cord
        p.obj(union(ellipse(w * 0.72, h_ * 0.72, w * 0.07, h_ * 0.13), rect(w * 0.7, h_ * 0.5, w * 0.04, h_ * 0.1)), ('Q', 'S', 'T'))
        p.line((w * 0.6, h_ * 0.6), (w * 0.7, h_ * 0.52), 'A')
        # the straw hat behind, tilted
        p.obj(ellipse(w * 0.18, h_ * 0.78, w * 0.13, h_ * 0.06), 'straw')
        p.obj(ellipse(w * 0.18, h_ * 0.7, w * 0.07, h_ * 0.07), 'straw')
        if big:
            p.line((w * 0.36, h_ * 0.9), (w * 0.33, h_ * 0.98), 'J')
            p.line((w * 0.56, h_ * 0.9), (w * 0.59, h_ * 0.98), 'J')

    def tea_house(p):
        w, h_, big = p.w, p.h, p.big
        interior(p)
        shoji(p, w * 0.04, h_ * 0.06, w * 0.5, h_ * 0.6)
        p.obj(rect(-1, h_ * 0.7, w + 2, h_ * 0.32), ('H', 'H', 'I'))
        if big:
            for x in range(0, w, 18):
                p.line((x, h_ * 0.7), (x, h_), 'I')
        # the iron kettle with steam, two cups on a tray, a lantern
        p.obj(ellipse(w * 0.36, h_ * 0.58, w * 0.14, h_ * 0.16), 'iron')
        p.obj(capsule((w * 0.22, h_ * 0.42), (w * 0.5, h_ * 0.42), k(p, 0.6, 1.2)), ('L', 'M', 'X'))
        p.obj(capsule((w * 0.48, h_ * 0.56), (w * 0.56, h_ * 0.48), k(p, 0.8, 1.8)), 'iron')
        p.obj(disc(w * 0.36, h_ * 0.42, k(p, 1.2, 2.5)), 'iron')
        for i, (x, y) in enumerate(((0.3, 0.3), (0.34, 0.2), (0.3, 0.1))):
            p.obj(disc(w * x, h_ * y, k(p, 1.4, 3) + i * 0.3), ('B', 'B', 'K'), outline=False)
        p.obj(rect(w * 0.58, h_ * 0.7, w * 0.34, h_ * 0.06), 'red')
        for x in (0.66, 0.82):
            p.obj(poly([(w * x - w * 0.04, h_ * 0.6), (w * x + w * 0.04, h_ * 0.6), (w * x + w * 0.03, h_ * 0.7), (w * x - w * 0.03, h_ * 0.7)]), ('E', 'F', 'G'))
            p.fill(rect(w * x - w * 0.03, h_ * 0.6, w * 0.06, 1), 'G')
        lantern(p, w * 0.8, h_ * 0.26, k(p, 3, 6))

    # ---- the four medieval base cards, in the old look
    def artisan(p):
        w, h_, big = p.w, p.h, p.big
        interior(p)
        p.obj(rect(-1, h_ * 0.68, w + 2, h_ * 0.34), 'wood')
        if big:
            p.hatch(rect(0, h_ * 0.74, w, h_ * 0.26), 'J', step=6, slope=0)
        # a carved wooden saint on the bench, half finished: the head carved, the base still a block
        cx = w * 0.42
        p.obj(rect(cx - w * 0.1, h_ * 0.5, w * 0.2, h_ * 0.2), ('H', 'I', 'J'))
        p.obj(poly([(cx - w * 0.07, h_ * 0.52), (cx - w * 0.05, h_ * 0.24), (cx + w * 0.05, h_ * 0.24), (cx + w * 0.07, h_ * 0.52)]), ('H', 'I', 'J'))
        p.obj(disc(cx, h_ * 0.18, k(p, 2.5, 6)), ('H', 'I', 'J'))
        if big:
            p.line((cx - 3, h_ * 0.32), (cx + 3, h_ * 0.46), 'J')
            p.set(cx - 2, h_ * 0.17, 'J'); p.set(cx + 2, h_ * 0.17, 'J')
        # shavings on the bench
        for x in (0.22, 0.28, 0.6, 0.66):
            p.obj(minus(disc(w * x, h_ * 0.66, k(p, 1.5, 3)), disc(w * x + 1, h_ * 0.65, k(p, 1, 2))), 'straw', outline=False)
        # the mallet and chisels on the wall
        p.obj(rect(w * 0.7, h_ * 0.14, w * 0.24, k(p, 1, 2)), 'darkwood')
        for i, x in enumerate((0.74, 0.8, 0.86)):
            p.obj(rect(w * x, h_ * 0.16, k(p, 1, 2), h_ * 0.26), 'wood')
            p.obj(rect(w * x, h_ * 0.42, k(p, 1, 2), h_ * 0.08), 'iron')
        p.obj(capsule((w * 0.62, h_ * 0.62), (w * 0.76, h_ * 0.62), k(p, 0.6, 1.2)), 'wood')
        p.obj(rect(w * 0.76, h_ * 0.55, w * 0.1, h_ * 0.13), 'darkwood')

    def harbinger(p):
        w, h_, big = p.w, p.h, p.big
        dawn_sky(p, int(h_ * 0.7))
        hills(p, int(h_ * 0.7), bumps=((0.1, 0.3), (0.6, 0.35)))
        # a signpost at a crossroads, a raven on top, calling
        p.obj(rect(w * 0.46, h_ * 0.28, k(p, 2, 4), h_ * 0.74), 'wood')
        p.obj(poly([(w * 0.2, h_ * 0.36), (w * 0.46, h_ * 0.36), (w * 0.46, h_ * 0.48), (w * 0.2, h_ * 0.48), (w * 0.16, h_ * 0.42)]), 'wood')
        p.obj(poly([(w * 0.5, h_ * 0.52), (w * 0.78, h_ * 0.52), (w * 0.82, h_ * 0.58), (w * 0.78, h_ * 0.64), (w * 0.5, h_ * 0.64)]), 'wood')
        if big:
            p.line((w * 0.24, h_ * 0.42), (w * 0.42, h_ * 0.42), 'J')
            p.line((w * 0.54, h_ * 0.58), (w * 0.74, h_ * 0.58), 'J')
        cx, cy = w * 0.48, h_ * 0.2
        p.obj(ellipse(cx, cy, w * 0.07, h_ * 0.09), ('M', 'X', 'A'))
        p.obj(disc(cx + w * 0.05, cy - h_ * 0.08, k(p, 2, 4)), ('M', 'X', 'A'))
        p.obj(poly([(cx + w * 0.08, cy - h_ * 0.1), (cx + w * 0.14, cy - h_ * 0.12), (cx + w * 0.08, cy - h_ * 0.06)]), 'gold')
        p.obj(poly([(cx - w * 0.04, cy), (cx - w * 0.14, cy + h_ * 0.08), (cx - w * 0.04, cy + h_ * 0.06)]), ('M', 'X', 'A'))
        p.set(cx + w * 0.055, cy - h_ * 0.09, 'B')
        if big:
            for i in range(3):
                p.line((cx + w * (0.17 + 0.04 * i), cy - h_ * (0.16 + 0.04 * i)), (cx + w * (0.19 + 0.04 * i), cy - h_ * (0.08 + 0.04 * i)), 'J')
        # a road going off
        p.obj(poly([(w * 0.3, h_ + 1), (w * 0.44, h_ * 0.72), (w * 0.52, h_ * 0.72), (w * 0.7, h_ + 1)]), 'straw', outline=False)

    def merchant(p):
        w, h_, big = p.w, p.h, p.big
        sky(p, int(h_ * 0.6))
        hills(p, int(h_ * 0.6))
        p.obj(rect(-1, h_ * 0.82, w + 2, h_ * 0.2), 'stone')
        # a handcart piled with sacks and a chest, a silver coin sign on a pole
        p.obj(rect(w * 0.12, h_ * 0.56, w * 0.56, h_ * 0.12), 'wood')
        p.obj(capsule((w * 0.68, h_ * 0.6), (w * 0.9, h_ * 0.5), k(p, 0.7, 1.4)), 'wood')
        for cx in (0.24, 0.56):
            p.obj(disc(w * cx, h_ * 0.76, k(p, 4, 9)), 'darkwood')
            p.fill(disc(w * cx, h_ * 0.76, k(p, 1, 2.5)), 'H')
        for cx, cy, mat in ((0.22, 0.44, 'cloth'), (0.36, 0.4, 'straw'), (0.3, 0.3, 'cloth')):
            sack = union(ellipse(w * cx, h_ * cy, w * 0.08, h_ * 0.13), poly([(w * cx - 2, h_ * (cy - 0.12)), (w * cx, h_ * (cy - 0.2)), (w * cx + 2, h_ * (cy - 0.12))]))
            p.obj(sack, mat)
        p.obj(rect(w * 0.46, h_ * 0.36, w * 0.2, h_ * 0.2), ('H', 'I', 'J'))
        p.fill(rect(w * 0.46, h_ * 0.42, w * 0.2, k(p, 1, 2)), 'O')
        p.obj(rect(w * 0.84, h_ * 0.08, k(p, 1, 2), h_ * 0.76), 'darkwood')
        p.obj(disc(w * 0.86, h_ * 0.16, k(p, 3.5, 8)), 'silver')
        if big:
            p.fill(minus(disc(w * 0.86 - 1, h_ * 0.16, 4), disc(w * 0.86 + 1, h_ * 0.16 - 1, 3.6)), 'M')

    def poacher(p):
        w, h_, big = p.w, p.h, p.big
        p.band(0, h_, 'G')
        # a dark wood: trunks and undergrowth
        for x in (0.06, 0.3, 0.72, 0.94):
            p.obj(rect(w * x, -1, k(p, 3, 7), h_ * 0.8), 'darkwood')
        p.obj(rect(-1, h_ * 0.76, w + 2, h_ * 0.26), 'leaf')
        if big:
            p.hatch(rect(0, h_ * 0.8, w, h_ * 0.2), 'G', step=4)
            for x, y in ((14, 10), (52, 6), (88, 14)):
                p.obj(ellipse(x, y, 10, 5), ('F', 'G', 'G'), outline=False)
        # a bulging sack with a rabbit's ears out of the top, a snare loop, a bow
        p.obj(ellipse(w * 0.46, h_ * 0.66, w * 0.14, h_ * 0.2), ('H', 'I', 'J'))
        if big:
            p.hatch(ellipse(w * 0.46, h_ * 0.66, w * 0.14, h_ * 0.2), 'J', step=5, where=lambda x, y: y > h_ * 0.7)
        p.obj(rect(w * 0.42, h_ * 0.42, w * 0.08, h_ * 0.06), ('H', 'I', 'J'))
        p.line((w * 0.41, h_ * 0.47), (w * 0.51, h_ * 0.47), 'J')
        for sx in (-1, 1):
            p.obj(ellipse(w * (0.46 + sx * 0.025), h_ * 0.28, k(p, 1, 2), h_ * 0.1), ('B', 'K', 'L'))
        p.obj(minus(ellipse(w * 0.78, h_ * 0.72, w * 0.07, h_ * 0.07), ellipse(w * 0.78, h_ * 0.72, w * 0.07 - k(p, 1, 2), h_ * 0.07 - k(p, 1, 2))), 'straw', outline=False)
        p.line((w * 0.85, h_ * 0.72), (w * 0.9, h_ * 0.5), 'O')
        bow = [(w * 0.18 + math.sin(t / 10.0 * math.pi) * w * 0.08, h_ * (0.3 + 0.05 * t)) for t in range(11)]
        for a, b in zip(bow, bow[1:]):
            p.obj(capsule(a, b, k(p, 0.6, 1.2)), 'wood')
        p.line(bow[0], bow[-1], 'B')

    # ================================================================================================ events
    def amass(p):
        w, h_, big = p.w, p.h, p.big
        interior(p)
        p.obj(rect(-1, h_ * 0.8, w + 2, h_ * 0.22), ('H', 'H', 'I'))
        # bundles of scrolls stacked into a heap, the newest being added on top
        for row, n in enumerate((4, 3, 2)):
            for i in range(n):
                cx = w * (0.5 + (i - (n - 1) / 2.0) * 0.18)
                cy = h_ * (0.72 - row * 0.2)
                p.obj(ellipse(cx, cy, w * 0.09, h_ * 0.1), ('B', 'B', 'K'))
                p.fill(ellipse(cx + w * 0.07, cy, w * 0.02, h_ * 0.07), 'K')
                p.line((cx - w * 0.01, cy - h_ * 0.1 + 1), (cx - w * 0.01, cy + h_ * 0.1 - 1), 'S')
        p.obj(ellipse(w * 0.62, h_ * 0.12, w * 0.09, h_ * 0.09), ('N', 'N', 'O'))
        p.line((w * 0.61, h_ * 0.04), (w * 0.61, h_ * 0.2), 'S')
        if big:
            p.line((w * 0.72, h_ * 0.04), (w * 0.76, h_ * 0.0), 'N')
            p.line((w * 0.5, h_ * 0.04), (w * 0.46, h_ * 0.0), 'N')

    def asceticism(p):
        w, h_, big = p.w, p.h, p.big
        p.band(0, h_, 'K')
        p.band(0, int(h_ * 0.7), 'B')
        p.dither_row(int(h_ * 0.7) - 1, 'K', 0)
        # an empty room: one begging bowl, a ringed staff leaning on the wall, one candle
        p.obj(rect(-1, h_ * 0.7, w + 2, h_ * 0.32), ('K', 'K', 'L'), outline=False)
        if big:
            for x in range(0, w, 14):
                p.line((x, h_ * 0.7), (x - 8, h_), 'L')
        p.obj(capsule((w * 0.72, h_ * 0.86), (w * 0.82, h_ * 0.06), k(p, 0.7, 1.4)), 'wood')
        top = (w * 0.82, h_ * 0.08)
        for r in (k(p, 2, 4.5),):
            p.fill(minus(disc(top[0], top[1] + r, r), disc(top[0], top[1] + r, r - 1)), 'M')
            for a in (200, 340):
                p.fill(disc(top[0] + math.cos(math.radians(a)) * r, top[1] + r - math.sin(math.radians(a)) * r, k(p, 0.6, 1.2)), 'O')
        bowl = minus(ellipse(w * 0.36, h_ * 0.7, w * 0.14, h_ * 0.18), rect(0, 0, w, h_ * 0.7))
        p.obj(bowl, 'darkwood')
        p.obj(ellipse(w * 0.36, h_ * 0.7, w * 0.14, h_ * 0.04), ('J', 'X', 'X'))
        p.obj(rect(w * 0.14, h_ * 0.56, k(p, 2, 4), h_ * 0.18), 'paper')
        p.set(w * 0.14 + k(p, 0.5, 1.5), h_ * 0.5, 'O')
        p.set(w * 0.14 + k(p, 0.5, 1.5), h_ * 0.46, 'N')

    def continue_(p):
        w, h_, big = p.w, p.h, p.big
        sky(p, int(h_ * 0.4))
        hills(p, int(h_ * 0.4))
        water(p, h_ * 0.76)
        # a water wheel turning by a mill: the loop of going round again
        p.obj(rect(w * 0.06, h_ * 0.28, w * 0.36, h_ * 0.48), ('B', 'K', 'L'))
        roof(p, w * 0.04, w * 0.44, h_ * 0.28, h_ * 0.16, 'darkwood')
        p.obj(rect(w * 0.18, h_ * 0.5, w * 0.1, h_ * 0.26), 'darkwood')
        cx, cy, r = w * 0.66, h_ * 0.58, h_ * 0.34
        p.obj(disc(cx, cy, r), 'wood')
        p.fill(disc(cx, cy, r - k(p, 2, 4)), 'J')
        p.obj(disc(cx, cy, k(p, 2, 4)), 'darkwood')
        n = 8 if not big else 12
        for i in range(n):
            a = math.radians(i * 360.0 / n + 8)
            p.line((cx, cy), (cx + math.cos(a) * r, cy + math.sin(a) * r), 'H')
            p.obj(rect(cx + math.cos(a) * r - 1, cy + math.sin(a) * r - 1, k(p, 2, 3), k(p, 2, 3)), 'wood', outline=False)
        # the water falling off its paddles
        for x in (0.84, 0.88):
            p.line((w * x, h_ * 0.6), (w * x, h_ * 0.8), 'U')
        # an arrow round the wheel: again
        arc = [(cx + math.cos(math.radians(a)) * (r + k(p, 3, 6)), cy + math.sin(math.radians(a)) * (r + k(p, 3, 6))) for a in range(200, 330, 10)]
        for a, b in zip(arc, arc[1:]):
            p.line(a, b, 'S', k(p, 1, 2))
        ex, ey = arc[-1]
        p.obj(poly([(ex - k(p, 2, 4), ey - k(p, 2, 4)), (ex + k(p, 3, 6), ey + k(p, 0, 1)), (ex - k(p, 1, 2), ey + k(p, 3, 6))]), ('Q', 'S', 'T'), outline=False)

    def credit(p):
        w, h_, big = p.w, p.h, p.big
        interior(p)
        p.obj(rect(-1, h_ * 0.7, w + 2, h_ * 0.32), 'wood')
        # a long tally stick, notched, split in two halves: one for each party
        for dy, mat in ((0.0, ('H', 'H', 'I')), (0.16, ('H', 'I', 'J'))):
            p.obj(rect(w * 0.08, h_ * (0.34 + dy), w * 0.6, h_ * 0.12), mat)
            for i in range(5 if not big else 9):
                x = w * 0.12 + i * w * 0.06
                p.line((x, h_ * (0.34 + dy)), (x, h_ * (0.34 + dy) + k(p, 2, 4)), 'J')
        # a written slip with a seal and the brush
        slip = poly([(w * 0.62, h_ * 0.08), (w * 0.9, h_ * 0.12), (w * 0.86, h_ * 0.66), (w * 0.58, h_ * 0.62)])
        p.obj(slip, 'paper')
        if big:
            for x in (0.68, 0.74, 0.8):
                p.line((w * x, h_ * 0.16), (w * (x - 0.02), h_ * 0.46), 'M')
        p.obj(rect(w * 0.7, h_ * 0.48, w * 0.08, h_ * 0.1), ('Q', 'S', 'T'), outline=big)
        p.obj(capsule((w * 0.4, h_ * 0.86), (w * 0.62, h_ * 0.76), k(p, 0.6, 1.2)), 'wood')
        coin(p, w * 0.2, h_ * 0.82, k(p, 2.5, 5), holed=True)

    def foresight(p):
        w, h_, big = p.w, p.h, p.big
        dusk_sky(p, int(h_ * 0.6))
        water(p, h_ * 0.6)
        # a lone lighthouse lantern on a cliff, its beam reaching far out to a ship
        cliff = poly([(-1, h_ * 0.4), (w * 0.24, h_ * 0.44), (w * 0.34, h_ * 0.7), (w * 0.38, h_ + 1), (-1, h_ + 1)])
        p.obj(cliff, 'stone')
        p.obj(rect(w * 0.1, h_ * 0.18, w * 0.1, h_ * 0.26), ('B', 'K', 'L'))
        roof(p, w * 0.08, w * 0.22, h_ * 0.18, h_ * 0.08, 'darkwood')
        p.obj(rect(w * 0.13, h_ * 0.24, w * 0.04, h_ * 0.08), ('N', 'N', 'O'), outline=False)
        beam = poly([(w * 0.17, h_ * 0.26), (w * 0.96, h_ * 0.14), (w * 0.96, h_ * 0.44), (w * 0.17, h_ * 0.3)])
        for x, y in beam:
            if (x + y) % 2 == 0:
                p.set(x, y, 'N')
        p.obj(poly([(w * 0.78, h_ * 0.58), (w * 0.92, h_ * 0.58), (w * 0.9, h_ * 0.64), (w * 0.8, h_ * 0.64)]), 'wood')
        p.obj(rect(w * 0.82, h_ * 0.38, w * 0.06, h_ * 0.18), ('B', 'K', 'L'))

    def gather(p):
        w, h_, big = p.w, p.h, p.big
        sky(p, int(h_ * 0.34))
        water(p, h_ * 0.34)
        # a net hauled up out of the water with three big fish in it
        top = h_ * 0.06
        p.obj(capsule((w * 0.5, -2), (w * 0.5, top + 2), k(p, 0.6, 1.2)), 'straw')
        net = poly([(w * 0.5, top), (w * 0.82, h_ * 0.6), (w * 0.7, h_ * 0.96), (w * 0.3, h_ * 0.96), (w * 0.18, h_ * 0.6)])
        for i, (fx, fy, ang) in enumerate(((0.38, 0.62, 10), (0.6, 0.7, -12), (0.5, 0.86, 4))):
            cx, cy = w * fx, h_ * fy
            body = ellipse(cx, cy, w * 0.12, h_ * 0.08)
            p.obj(body, ('U', 'V', 'W') if i != 1 else 'red')
            p.obj(poly([(cx + w * 0.11, cy), (cx + w * 0.17, cy - h_ * 0.07), (cx + w * 0.17, cy + h_ * 0.07)]), ('U', 'V', 'W') if i != 1 else 'red')
            p.set(cx - w * 0.08, cy - 1, 'A')
        # the mesh over them
        for x, y in net:
            u = x - w * 0.5
            if (int(x + y) % k(p, 3, 5) == 0 or int(x - y) % k(p, 3, 5) == 0):
                p.set(x, y, 'P')
        edge = [(w * 0.5, top), (w * 0.82, h_ * 0.6), (w * 0.7, h_ * 0.96), (w * 0.3, h_ * 0.96), (w * 0.18, h_ * 0.6), (w * 0.5, top)]
        for a, b in zip(edge, edge[1:]):
            p.line(a, b, 'J')

    def kintsugi(p):
        w, h_, big = p.w, p.h, p.big
        p.band(0, h_, 'X')
        p.obj(poly([(0, h_ * 0.66), (w, h_ * 0.6), (w, h_), (0, h_)]), ('T', 'T', 'T'), outline=False)
        if big:
            p.hatch(rect(0, h_ * 0.7, w, h_ * 0.3), 'X', step=6)
        # a wide tea bowl, mended with gold seams that run across it
        cx = w * 0.5
        bowl = union(minus(ellipse(cx, h_ * 0.38, w * 0.3, h_ * 0.5), rect(0, 0, w, h_ * 0.38)), ellipse(cx, h_ * 0.38, w * 0.3, h_ * 0.08))
        p.obj(bowl, ('K', 'L', 'M'))
        p.obj(ellipse(cx, h_ * 0.38, w * 0.27, h_ * 0.06), ('M', 'X', 'X'), outline=False)
        p.obj(rect(cx - w * 0.1, h_ * 0.86, w * 0.2, h_ * 0.06), ('K', 'L', 'M'))
        seams = [[(0.26, 0.44), (0.36, 0.56), (0.34, 0.68), (0.44, 0.84)], [(0.62, 0.42), (0.56, 0.56), (0.66, 0.66), (0.62, 0.8)],
                 [(0.36, 0.56), (0.5, 0.6), (0.56, 0.56)]]
        for s in seams:
            for a, b in zip(s, s[1:]):
                p.line((w * a[0], h_ * a[1]), (w * b[0], h_ * b[1]), 'O', k(p, 1, 2))
        if big:
            for s in seams:
                for a, b in zip(s, s[1:]):
                    p.line((w * a[0] - 1, h_ * a[1]), (w * b[0] - 1, h_ * b[1]), 'N')
            p.set(w * 0.36, h_ * 0.56, 'B')

    def practice(p):
        w, h_, big = p.w, p.h, p.big
        sky(p, int(h_ * 0.62))
        p.obj(rect(-1, h_ * 0.62, w + 2, h_ * 0.4), 'straw', outline=False)
        if big:
            p.hatch(rect(0, h_ * 0.66, w, h_ * 0.34), 'O', step=7, slope=0)
        # a straw training post with a cross arm, and a wooden sword struck into it twice
        cx = w * 0.42
        p.obj(rect(cx - k(p, 1, 2), h_ * 0.16, k(p, 3, 5), h_ * 0.8), 'wood')
        p.obj(rect(cx - w * 0.2, h_ * 0.34, w * 0.4, k(p, 2, 4)), 'wood')
        p.obj(ellipse(cx, h_ * 0.56, w * 0.11, h_ * 0.2), 'straw')
        for yy in (0.48, 0.6):
            p.line((cx - w * 0.1, h_ * yy), (cx + w * 0.1, h_ * yy), 'J')
        p.obj(ellipse(cx, h_ * 0.14, w * 0.07, h_ * 0.1), 'straw')
        # strike marks: two
        for dy in (0.44, 0.62):
            p.line((cx - w * 0.04, h_ * dy - 2), (cx + w * 0.04, h_ * dy + 2), 'S')
        p.obj(capsule((w * 0.62, h_ * 0.9), (w * 0.86, h_ * 0.14), k(p, 0.9, 1.8)), ('H', 'I', 'J'))
        p.obj(rect(w * 0.64, h_ * 0.74, w * 0.06, k(p, 1, 2)), 'darkwood')

    def receive_tribute(p):
        w, h_, big = p.w, p.h, p.big
        interior(p)
        p.obj(rect(-1, h_ * 0.76, w + 2, h_ * 0.26), ('H', 'H', 'I'))
        # gifts on a low red stand: wrapped boxes tied with cords, a gourd, a bolt of cloth
        p.obj(rect(w * 0.08, h_ * 0.64, w * 0.84, h_ * 0.12), 'red')
        boxes = ((0.12, 0.34, 0.22, 0.3, ('B', 'B', 'K')), (0.36, 0.2, 0.2, 0.44, 'gold'), (0.6, 0.4, 0.16, 0.24, ('U', 'V', 'W')))
        for x, y, bw, bh, mat in boxes:
            p.obj(rect(w * x, h_ * y, w * bw, h_ * bh), mat)
            p.line((w * (x + bw / 2), h_ * y), (w * (x + bw / 2), h_ * (y + bh) - 1), 'S')
            p.line((w * x, h_ * (y + bh / 2)), (w * (x + bw) - 1, h_ * (y + bh / 2)), 'S')
            p.obj(disc(w * (x + bw / 2), h_ * y - k(p, 1, 2), k(p, 1.2, 2.5)), ('Q', 'S', 'T'), outline=False)
        p.obj(union(disc(w * 0.84, h_ * 0.52, k(p, 3, 7)), disc(w * 0.84, h_ * 0.36, k(p, 2, 4.5))), 'straw')
        p.fill(rect(w * 0.82, h_ * 0.43, k(p, 2, 4), 1), 'S')

    def sea_trade(p):
        w, h_, big = p.w, p.h, p.big
        sky(p, int(h_ * 0.54))
        p.obj(rect(-1, h_ * 0.5, w + 2, 2), ('D', 'D', 'D'), outline=False)
        water(p, h_ * 0.56)
        # two trading ships with batten sails, one near and one far
        for sx, sy, sc in ((0.22, 0.6, 0.55), (0.6, 0.82, 1.0)):
            hull = poly([(w * (sx - 0.18 * sc), h_ * sy - h_ * 0.1 * sc), (w * (sx + 0.22 * sc), h_ * sy - h_ * 0.12 * sc),
                         (w * (sx + 0.16 * sc), h_ * sy), (w * (sx - 0.14 * sc), h_ * sy)])
            p.obj(hull, 'wood')
            mx = w * sx
            p.obj(rect(mx - k(p, 0.5, 1), h_ * (sy - 0.7 * sc), k(p, 1, 2), h_ * 0.6 * sc), 'darkwood')
            sail = poly([(mx - w * 0.11 * sc, h_ * (sy - 0.66 * sc)), (mx + w * 0.1 * sc, h_ * (sy - 0.68 * sc)),
                         (mx + w * 0.12 * sc, h_ * (sy - 0.18 * sc)), (mx - w * 0.12 * sc, h_ * (sy - 0.16 * sc))])
            p.obj(sail, ('Q', 'S', 'T') if sc > 0.7 else ('B', 'K', 'L'))
            if big and sc > 0.7:
                for t in (0.3, 0.45, 0.6):
                    p.line((mx - w * 0.115 * sc, h_ * (sy - (0.66 - t * 0.7) * sc)), (mx + w * 0.11 * sc, h_ * (sy - (0.68 - t * 0.7) * sc)), 'T')
        # crates on the near deck
        p.obj(rect(w * 0.7, h_ * 0.62, w * 0.08, h_ * 0.08), ('H', 'I', 'J'))

    # ================================================================================================ prophecies
    def approaching_army(p):
        w, h_, big = p.w, p.h, p.big
        dawn_sky(p, int(h_ * 0.5))
        ridge = poly([(-1, h_ * 0.56), (w * 0.3, h_ * 0.46), (w * 0.7, h_ * 0.5), (w + 1, h_ * 0.44), (w + 1, h_ + 1), (-1, h_ + 1)])
        p.obj(ridge, 'farleaf', outline=False)
        p.obj(rect(-1, h_ * 0.78, w + 2, h_ * 0.24), 'leaf')
        # a long line of tall narrow banners and spears over the ridge, dust rising
        n = 9 if big else 6
        for i in range(n):
            x = w * (0.06 + 0.88 * i / (n - 1))
            y0 = h_ * (0.5 - 0.04 * math.sin(i))
            p.line((x, y0 - h_ * 0.3), (x, y0 + h_ * 0.06), 'A')
            if i % 2 == 0:
                p.obj(rect(x + 1, y0 - h_ * 0.3, k(p, 2, 5), h_ * 0.18), ('Q', 'S', 'T') if i % 4 == 0 else ('B', 'K', 'L'), outline=big)
            else:
                p.set(x, y0 - h_ * 0.32, 'L')
        if big:
            for i in range(30):
                x = (i * 37) % w
                p.set(x, h_ * 0.56 + (i * 7) % 6, 'K')
        # the one helmeted rider in front, small
        person(p, w * 0.5, h_ * 0.92, h_ * 0.4, robe=('V', 'W', 'X'), hat='tall')

    def biding_time(p):
        w, h_, big = p.w, p.h, p.big
        sky(p, int(h_ * 0.5))
        hills(p, int(h_ * 0.5), mat='farleaf')
        water(p, h_ * 0.58)
        # reeds at the side
        for x in (0.06, 0.1, 0.9, 0.94):
            p.line((w * x, h_ * 0.4), (w * x, h_ * 0.7), 'G')
            p.obj(ellipse(w * x, h_ * 0.42, k(p, 0.8, 1.5), k(p, 2, 4)), ('I', 'J', 'J'), outline=False)
        # a heron standing still on one leg, waiting
        cx = w * 0.48
        p.line((cx, h_ * 0.62), (cx, h_ * 0.9), 'P')
        p.obj(ellipse(cx + w * 0.02, h_ * 0.52, w * 0.1, h_ * 0.13), ('B', 'K', 'L'))
        p.obj(poly([(cx + w * 0.1, h_ * 0.5), (cx + w * 0.16, h_ * 0.56), (cx + w * 0.08, h_ * 0.58)]), ('L', 'M', 'X'))
        neck = [(cx - w * 0.04, h_ * 0.46), (cx - w * 0.08, h_ * 0.34), (cx - w * 0.04, h_ * 0.22)]
        for a, b in zip(neck, neck[1:]):
            p.obj(capsule(a, b, k(p, 1.0, 2.2)), ('B', 'K', 'L'), outline=False)
        p.obj(disc(cx - w * 0.04, h_ * 0.2, k(p, 1.6, 3.5)), ('B', 'K', 'L'))
        p.fill(rect(cx - w * 0.04, h_ * 0.16, k(p, 2, 5), 1), 'X')
        p.obj(poly([(cx - w * 0.06, h_ * 0.19), (cx - w * 0.16, h_ * 0.22), (cx - w * 0.06, h_ * 0.22)]), 'gold')
        p.set(cx - w * 0.045, h_ * 0.19, 'A')
        # its still reflection
        for yy in range(int(h_ * 0.92), h_, 2):
            p.set(cx, yy, 'K')

    def bureaucracy(p):
        w, h_, big = p.w, p.h, p.big
        p.band(0, h_, 'J')
        # a wall of pigeonholes, every one stuffed with scrolls
        cols, rows = (6, 3) if not big else (8, 4)
        cw, ch = w / cols, h_ * 0.7 / rows
        for r in range(rows):
            for c in range(cols):
                x, y = c * cw, r * ch
                p.obj(rect(x + 1, y + 1, cw - 2, ch - 2), ('X', 'X', 'X'), outline=False)
                for s in range(2 if not big else 3):
                    p.obj(disc(x + cw * (0.3 + 0.22 * s), y + ch * 0.6, k(p, 1.3, 2.8)), ('B', 'B', 'K'), outline=False)
                    p.set(x + cw * (0.3 + 0.22 * s), y + ch * 0.6, 'K')
        # the clerk's desk with a sheet and the big red seal
        p.obj(rect(-1, h_ * 0.72, w + 2, h_ * 0.3), 'wood')
        p.obj(poly([(w * 0.3, h_ * 0.76), (w * 0.6, h_ * 0.74), (w * 0.62, h_ * 0.96), (w * 0.32, h_ * 0.98)]), 'paper')
        p.obj(rect(w * 0.48, h_ * 0.8, w * 0.08, h_ * 0.12), ('Q', 'S', 'T'), outline=big)
        if big:
            for kk in range(3):
                p.line((w * 0.34, h_ * (0.8 + 0.04 * kk)), (w * 0.45, h_ * (0.79 + 0.04 * kk)), 'M')
        p.obj(rect(w * 0.74, h_ * 0.62, w * 0.1, h_ * 0.14), ('Q', 'S', 'T'))
        p.obj(rect(w * 0.77, h_ * 0.46, w * 0.04, h_ * 0.16), 'darkwood')

    def divine_wind(p):
        w, h_, big = p.w, p.h, p.big
        p.band(0, h_, 'X')
        # the typhoon: a dark spiral of cloud turning over the sea
        cx, cy = w * 0.62, h_ * 0.3
        for i in range(260):
            t = i / 259.0
            a = t * math.pi * 4.2
            r = (0.04 + 0.5 * t) * w
            x, y = cx + math.cos(a) * r, cy + math.sin(a) * r * 0.42
            p.obj(disc(x, y, k(p, 1.2, 2.6) + t * k(p, 1.2, 3)), ('L', 'L', 'M') if i % 40 < 30 else ('K', 'K', 'L'), outline=False)
        p.obj(disc(cx, cy, k(p, 1.5, 3)), ('C', 'C', 'D'), outline=False)
        water(p, h_ * 0.66, mat=('U', 'V', 'W'))
        # a pine on a rock, bent flat by the wind, leaves torn away
        p.obj(ellipse(w * 0.14, h_ * 0.78, w * 0.16, h_ * 0.16), 'stone')
        trunk = [(w * 0.1, h_ * 0.68), (w * 0.16, h_ * 0.5), (w * 0.3, h_ * 0.42), (w * 0.42, h_ * 0.44)]
        for a2, b2 in zip(trunk, trunk[1:]):
            p.obj(capsule(a2, b2, k(p, 1.0, 2.2)), 'darkwood')
        for x, y in ((0.24, 0.4), (0.34, 0.38), (0.44, 0.42)):
            p.obj(ellipse(w * x, h_ * y, w * 0.06, h_ * 0.04), ('F', 'G', 'G'))
        for x, y in ((0.52, 0.5), (0.6, 0.56), (0.7, 0.48), (0.8, 0.58), (0.9, 0.52)):
            p.set(w * x, h_ * y, 'F')
            if big:
                p.set(w * x + 1, h_ * y, 'G')
        # streaks of rain and spray driven sideways
        for i in range(10 if big else 6):
            x, y = (i * 29 + 7) % w, h_ * 0.2 + (i * 13) % int(h_ * 0.44)
            p.line((x, y), (x + k(p, 3, 7), y + k(p, 1, 2)), 'K')

    def enlightenment(p):
        w, h_, big = p.w, p.h, p.big
        p.band(0, h_, 'D')
        p.band(int(h_ * 0.75), h_, 'L')
        # a great pale sun disc behind a seated figure, on a flat rock, perfectly still
        p.obj(disc(w * 0.5, h_ * 0.46, h_ * 0.38), ('N', 'N', 'N'), outline=False)
        p.obj(ellipse(w * 0.5, h_ * 0.84, w * 0.3, h_ * 0.1), 'stone')
        cx = w * 0.5
        p.obj(ellipse(cx, h_ * 0.72, w * 0.16, h_ * 0.08), ('L', 'M', 'X'))
        p.obj(poly([(cx - w * 0.08, h_ * 0.7), (cx - w * 0.05, h_ * 0.38), (cx + w * 0.05, h_ * 0.38), (cx + w * 0.08, h_ * 0.7)]), ('L', 'M', 'X'))
        p.obj(disc(cx, h_ * 0.3, k(p, 2.6, 6)), ('L', 'M', 'X'))
        p.obj(ellipse(cx, h_ * 0.62, w * 0.04, h_ * 0.04), ('L', 'M', 'X'))
        if big:
            p.fill(rect(cx - 3, h_ * 0.3, 2, 1), 'X')
            p.fill(rect(cx + 2, h_ * 0.3, 2, 1), 'X')
            for r in (h_ * 0.42, h_ * 0.47):
                for a in range(200, 341, 4):
                    p.set(w * 0.5 + math.cos(math.radians(a)) * r * 1.0, h_ * 0.46 + math.sin(math.radians(a)) * r, 'O')

    def flourishing_trade(p):
        w, h_, big = p.w, p.h, p.big
        sky(p, int(h_ * 0.4))
        p.obj(rect(-1, h_ * 0.82, w + 2, h_ * 0.2), 'stone')
        # a street of stalls, each with its own awning, and banners overhead
        p.line((0, h_ * 0.08), (w, h_ * 0.14), 'A')
        for i in range(8 if big else 5):
            x = w * (0.05 + i / (8.0 if big else 5.0))
            p.obj(poly([(x - 2, h_ * 0.1 + i * 0.6), (x + k(p, 3, 6), h_ * 0.1 + i * 0.6), (x + k(p, 1, 2), h_ * 0.24 + i * 0.6)]), ('Q', 'S', 'T') if i % 2 else 'gold', outline=False)
        stalls = ((0.0, ('Q', 'S', 'T')), (0.34, ('U', 'V', 'W')), (0.68, 'gold'))
        for x0, mat in stalls:
            p.obj(rect(w * (x0 + 0.02), h_ * 0.5, w * 0.28, h_ * 0.32), 'wood')
            p.obj(poly([(w * x0, h_ * 0.5), (w * (x0 + 0.32), h_ * 0.5), (w * (x0 + 0.28), h_ * 0.32), (w * (x0 + 0.04), h_ * 0.32)]), mat)
            for j in range(3 if not big else 4):
                g = ('red', 'gold', 'leaf', 'water')[(j + int(x0 * 10)) % 4]
                p.obj(disc(w * (x0 + 0.07 + 0.06 * j), h_ * 0.48, k(p, 1.6, 3.4)), g, outline=big)
        # a crowd: three small heads in front
        for x in (0.2, 0.5, 0.82):
            person(p, w * x, h_ * 1.02, h_ * 0.3, robe=('B', 'K', 'L') if x < 0.5 else ('Q', 'S', 'T'), hat='hair')

    def good_harvest(p):
        w, h_, big = p.w, p.h, p.big
        sky(p, int(h_ * 0.3))
        # golden rice terraces stepping down the hill
        for i in range(4 if not big else 6):
            y = h_ * (0.24 + i * (0.76 / (4 if not big else 6)))
            curve = poly([(-1, y + 2), (w * 0.4, y - 2), (w + 1, y + 3), (w + 1, h_ + 1), (-1, h_ + 1)])
            p.obj(curve, ('N', 'O', 'P') if i % 2 == 0 else ('O', 'O', 'P'), outline=True)
            if big:
                for x in range(i * 3 % 5, w, 5):
                    p.set(x, y + 3, 'P')
        # sheaves standing on the near terrace
        for x in (0.2, 0.5, 0.8):
            sx = w * x
            p.obj(poly([(sx - k(p, 3, 6), h_ * 0.96), (sx, h_ * 0.56), (sx + k(p, 3, 6), h_ * 0.96)]), 'straw')
            p.fill(rect(sx - k(p, 2, 3), h_ * 0.8, k(p, 4, 7), k(p, 1, 2)), 'J')

    def great_leader(p):
        w, h_, big = p.w, p.h, p.big
        dawn_sky(p, int(h_ * 0.7))
        hill = ellipse(w * 0.5, h_ * 1.1, w * 0.5, h_ * 0.42)
        p.obj(hill, 'leaf')
        # one figure on the hill top with a huge banner streaming in the wind
        cx = w * 0.44
        p.obj(rect(cx + w * 0.06, h_ * 0.02, k(p, 1, 2), h_ * 0.7), 'darkwood')
        flag = poly([(cx + w * 0.07, h_ * 0.04), (cx + w * 0.42, h_ * 0.1), (cx + w * 0.36, h_ * 0.22), (cx + w * 0.44, h_ * 0.34), (cx + w * 0.07, h_ * 0.38)])
        p.obj(flag, 'red')
        p.fill(minus(disc(cx + w * 0.2, h_ * 0.21, k(p, 2.5, 6)), disc(cx + w * 0.2, h_ * 0.21, k(p, 1.5, 4))), 'O')
        person(p, cx, h_ * 0.72, h_ * 0.4, robe=('V', 'W', 'X'), hat='tall', sash='O')
        p.obj(capsule((cx + w * 0.04, h_ * 0.5), (cx + w * 0.07, h_ * 0.46), k(p, 0.8, 1.6)), ('Q', 'Q', 'H'))

    def growth(p):
        w, h_, big = p.w, p.h, p.big
        sky(p, int(h_ * 0.36))
        hills(p, int(h_ * 0.36), mat='farleaf')
        water(p, h_ * 0.5, ripple=False)
        # rows of young green shoots in the flooded field, getting bigger towards us
        rows = 5 if not big else 7
        for r in range(rows):
            y = h_ * (0.54 + 0.46 * r / rows)
            step = 3 + r * (1 if not big else 2)
            size = 1 + r * (0.3 if not big else 0.7)
            for x in range((r * 2) % step, w, step):
                p.line((x, y), (x - size * 0.4, y - size * 1.6), 'F')
                if big and r > 2:
                    p.line((x, y), (x + size * 0.5, y - size * 1.3), 'E')
        if big:
            p.obj(disc(w * 0.84, h_ * 0.14, 6), ('N', 'N', 'O'), outline=False)

    def harsh_winter(p):
        w, h_, big = p.w, p.h, p.big
        p.band(0, h_, 'L')
        p.band(int(h_ * 0.7), h_, 'B')
        # a roofed gate deep in snow, its doors shut
        p.obj(rect(w * 0.2, h_ * 0.34, w * 0.6, h_ * 0.4), ('H', 'I', 'J'))
        p.obj(rect(w * 0.32, h_ * 0.42, w * 0.36, h_ * 0.32), 'darkwood')
        p.line((w * 0.5, h_ * 0.42), (w * 0.5, h_ * 0.74), 'X')
        roof(p, w * 0.12, w * 0.88, h_ * 0.34, h_ * 0.2, 'iron')
        snow = poly([(w * 0.08, h_ * 0.24), (w * 0.3, h_ * 0.12), (w * 0.7, h_ * 0.12), (w * 0.92, h_ * 0.24), (w * 0.8, h_ * 0.22), (w * 0.2, h_ * 0.22)])
        p.obj(snow, ('B', 'B', 'K'))
        drift = poly([(-1, h_ * 0.78), (w * 0.3, h_ * 0.72), (w * 0.7, h_ * 0.76), (w + 1, h_ * 0.7), (w + 1, h_ + 1), (-1, h_ + 1)])
        p.obj(drift, ('B', 'B', 'K'))
        # icicles and falling snow
        for x in range(int(w * 0.16), int(w * 0.86), k(p, 4, 7)):
            p.line((x, h_ * 0.35), (x, h_ * 0.35 + k(p, 1, 4)), 'C')
        for i in range(14 if big else 8):
            x = (i * 37 + 5) % w
            y = (i * 23 + 3) % int(h_ * 0.7)
            p.set(x, y, 'B')
            if big:
                p.set(x + 1, y, 'B')

    def kind_emperor(p):
        w, h_, big = p.w, p.h, p.big
        p.band(0, h_, 'T')
        # rays of light from above
        for i in range(-3, 4):
            ray = poly([(w * 0.5, -2), (w * (0.5 + 0.14 * i - 0.03), h_ + 1), (w * (0.5 + 0.14 * i + 0.03), h_ + 1)])
            p.fill(ray, 'S')
        # an open hand in a wide sleeve, a small wrapped gift resting on the palm
        sleeve = poly([(-1, h_ * 0.7), (w * 0.34, h_ * 0.6), (w * 0.4, h_ * 0.86), (-1, h_ + 1)])
        p.obj(sleeve, 'gold')
        if big:
            p.hatch(sleeve, 'P', step=5)
        palm = union(ellipse(w * 0.5, h_ * 0.7, w * 0.14, h_ * 0.1), rect(w * 0.38, h_ * 0.66, w * 0.08, h_ * 0.12))
        p.obj(palm, ('Q', 'Q', 'H'))
        for i in range(4):
            p.obj(capsule((w * (0.52 + 0.05 * i), h_ * 0.66), (w * (0.6 + 0.05 * i), h_ * (0.58 - 0.02 * (i % 2))), k(p, 0.9, 2.0)), ('Q', 'Q', 'H'))
        p.obj(capsule((w * 0.48, h_ * 0.62), (w * 0.5, h_ * 0.5), k(p, 0.9, 2.0)), ('Q', 'Q', 'H'))
        g = rect(w * 0.44, h_ * 0.3, w * 0.16, h_ * 0.28)
        p.obj(g, ('B', 'B', 'K'))
        p.line((w * 0.52, h_ * 0.3), (w * 0.52, h_ * 0.57), 'S')
        p.line((w * 0.44, h_ * 0.44), (w * 0.6, h_ * 0.44), 'S')
        p.obj(ellipse(w * 0.52, h_ * 0.27, k(p, 2.5, 5), k(p, 1.2, 2.5)), ('Q', 'S', 'T'), outline=big)

    def panic(p):
        w, h_, big = p.w, p.h, p.big
        p.band(0, h_, 'X')
        # flames behind the roofs
        for x, tall in ((0.1, 0.5), (0.3, 0.7), (0.56, 0.6), (0.82, 0.8)):
            p.obj(poly([(w * x - w * 0.1, h_ * 0.56), (w * x - w * 0.03, h_ * (0.56 - tall * 0.6)), (w * x, h_ * (0.56 - tall * 0.4)),
                        (w * x + w * 0.04, h_ * (0.56 - tall * 0.8)), (w * x + w * 0.1, h_ * 0.56)]), ('N', 'O', 'S'), outline=False)
        for x0 in (-0.04, 0.36, 0.7):
            p.obj(rect(w * (x0 + 0.04), h_ * 0.5, w * 0.24, h_ * 0.2), ('M', 'X', 'X'))
            roof(p, w * x0, w * (x0 + 0.32), h_ * 0.5, h_ * 0.12, ('M', 'X', 'A'))
        p.obj(rect(-1, h_ * 0.7, w + 2, h_ * 0.32), 'dusk')
        # figures running to the left with bundles, leaning forward
        for i, x in enumerate((0.2, 0.48, 0.76)):
            cx, base, hg = w * x, h_ * 0.98, h_ * (0.36 + 0.04 * (i % 2))
            body = poly([(cx - hg * 0.1, base - hg * 0.76), (cx + hg * 0.12, base - hg * 0.7), (cx + hg * 0.16, base - hg * 0.3), (cx - hg * 0.12, base - hg * 0.3)])
            p.obj(body, ('B', 'K', 'L') if i % 2 else ('Q', 'S', 'T'))
            p.obj(capsule((cx - hg * 0.02, base - hg * 0.3), (cx - hg * 0.24, base), k(p, 0.7, 1.4)), ('M', 'X', 'A'))
            p.obj(capsule((cx + hg * 0.06, base - hg * 0.3), (cx + hg * 0.2, base - hg * 0.05), k(p, 0.7, 1.4)), ('M', 'X', 'A'))
            p.obj(disc(cx - hg * 0.12, base - hg * 0.84, max(1.4, hg * 0.11)), ('Q', 'Q', 'H'))
            p.obj(disc(cx + hg * 0.14, base - hg * 0.72, max(1.6, hg * 0.15)), 'straw')

    def progress(p):
        w, h_, big = p.w, p.h, p.big
        sky(p, int(h_ * 0.86))
        p.obj(rect(-1, h_ * 0.86, w + 2, h_ * 0.16), 'stone')
        # a pagoda rising tier by tier, the top tier only scaffolding
        cx = w * 0.5
        tiers = 4 if big else 3
        for i in range(tiers):
            y = h_ * (0.86 - (i + 1) * 0.2)
            half = w * (0.26 - 0.05 * i)
            p.obj(rect(cx - half * 0.7, y, half * 1.4, h_ * 0.2), ('Q', 'S', 'T') if i % 2 == 0 else ('B', 'K', 'L'))
            roof(p, cx - half, cx + half, y + 1, h_ * 0.06, 'iron')
        top = h_ * (0.86 - (tiers + 1) * 0.2)
        # scaffolding poles and lashed crossbars over the unfinished top
        for x in (-0.12, 0.0, 0.12):
            p.line((cx + w * x, top - h_ * 0.08), (cx + w * x, top + h_ * 0.22), 'J')
        for y in (0.0, 0.1):
            p.line((cx - w * 0.14, top + h_ * y), (cx + w * 0.14, top + h_ * y), 'J')
        if big:
            p.line((cx - w * 0.12, top + h_ * 0.2), (cx + w * 0.12, top - h_ * 0.02), 'I')
        # a crane arm lifting a beam
        p.line((cx + w * 0.12, top - h_ * 0.08), (cx + w * 0.38, top - h_ * 0.08), 'J', k(p, 1, 2))
        p.line((cx + w * 0.36, top - h_ * 0.08), (cx + w * 0.36, top + h_ * 0.1), 'A')
        p.obj(rect(cx + w * 0.3, top + h_ * 0.1, w * 0.12, k(p, 2, 3)), 'wood')

    def rapid_expansion(p):
        w, h_, big = p.w, p.h, p.big
        sky(p, int(h_ * 0.5))
        hills(p, int(h_ * 0.5))
        p.obj(rect(-1, h_ * 0.82, w + 2, h_ * 0.2), 'straw')
        # a row of new houses: finished, half roofed, and a bare timber frame
        for i, (x0, stage) in enumerate(((0.02, 2), (0.36, 1), (0.68, 0))):
            bx, bw = w * x0, w * 0.28
            if stage >= 1:
                p.obj(rect(bx, h_ * 0.56, bw, h_ * 0.26), ('B', 'K', 'L'))
                p.obj(rect(bx + bw * 0.4, h_ * 0.62, bw * 0.2, h_ * 0.2), 'darkwood')
            if stage == 2:
                roof(p, bx - w * 0.02, bx + bw + w * 0.02, h_ * 0.56, h_ * 0.2, 'roof')
            elif stage == 1:
                roof(p, bx - w * 0.02, bx + bw * 0.55, h_ * 0.56, h_ * 0.2, 'roof')
                for x in range(int(bx + bw * 0.55), int(bx + bw), k(p, 2, 4)):
                    p.line((x, h_ * 0.38), (x, h_ * 0.56), 'J')
                p.line((bx + bw * 0.5, h_ * 0.36), (bx + bw, h_ * 0.36), 'J')
            else:
                for x in (bx, bx + bw * 0.5, bx + bw - 1):
                    p.line((x, h_ * 0.4), (x, h_ * 0.82), 'I', k(p, 1, 2))
                p.line((bx, h_ * 0.56), (bx + bw, h_ * 0.56), 'I', k(p, 1, 2))
                p.line((bx - w * 0.02, h_ * 0.5), (bx + bw * 0.5, h_ * 0.34), 'I', k(p, 1, 2))
                p.line((bx + bw * 0.5, h_ * 0.34), (bx + bw + w * 0.02, h_ * 0.5), 'I', k(p, 1, 2))
        if big:
            p.obj(rect(w * 0.88, h_ * 0.74, w * 0.1, h_ * 0.06), 'wood')
            p.obj(rect(w * 0.86, h_ * 0.8, w * 0.12, h_ * 0.05), 'wood')

    def sickness(p):
        w, h_, big = p.w, p.h, p.big
        interior(p)
        shoji(p, w * 0.6, h_ * 0.06, w * 0.36, h_ * 0.5)
        p.obj(rect(-1, h_ * 0.62, w + 2, h_ * 0.4), ('E', 'F', 'G'))
        if big:
            for y in range(int(h_ * 0.66), h_, 6):
                p.line((0, y), (w, y), 'G')
        # a quilt on a mat with a sleeper, a cloth on the brow
        p.obj(rect(w * 0.08, h_ * 0.64, w * 0.56, h_ * 0.24), ('B', 'K', 'L'))
        p.obj(rect(w * 0.22, h_ * 0.6, w * 0.44, h_ * 0.26), ('U', 'V', 'W'))
        if big:
            p.hatch(rect(w * 0.22 + 1, h_ * 0.62, w * 0.44 - 2, h_ * 0.22), 'W', step=6)
        p.obj(disc(w * 0.14, h_ * 0.64, k(p, 3, 6)), ('Q', 'Q', 'H'))
        p.obj(rect(w * 0.1, h_ * 0.56, w * 0.08, k(p, 1.5, 3)), ('B', 'B', 'K'))
        # a medicine pot steaming on a brazier, and a paper charm on the wall
        p.obj(rect(w * 0.74, h_ * 0.76, w * 0.14, h_ * 0.12), 'iron')
        p.obj(ellipse(w * 0.81, h_ * 0.7, w * 0.08, h_ * 0.08), 'copper')
        for i, (x, y) in enumerate(((0.8, 0.58), (0.84, 0.5), (0.8, 0.42))):
            p.obj(disc(w * x, h_ * y, k(p, 1.2, 2.5) + 0.3 * i), ('K', 'L', 'L'), outline=False)
        p.obj(rect(w * 0.34, h_ * 0.08, w * 0.08, h_ * 0.26), ('B', 'B', 'K'))
        if big:
            for yy in range(9, 22, 3):
                p.line((w * 0.36, yy), (w * 0.4, yy), 'T')

    K = [
        ('Alley', 'ALLEY', ['Action', 'Shadow'], 4, alley),
        ('Aristocrat', 'ARISTOCRAT', ['Action'], 3, aristocrat),
        ('Artist', 'ARTIST', ['Action'], 0, artist),
        ('Change', 'CHANGE', ['Action'], 4, change),
        ('Craftsman', 'CRAFTSMAN', ['Action'], 3, craftsman),
        ('Daimyo', 'DAIMYO', ['Action', 'Command'], 0, daimyo),
        ('Fishmonger', 'FISHMONGER', ['Action', 'Shadow'], 2, fishmonger),
        ('GoldMine', 'GOLD MINE', ['Action'], 5, gold_mine),
        ('ImperialEnvoy', 'IMPERIAL ENVOY', ['Action'], 5, imperial_envoy),
        ('Kitsune', 'KITSUNE', ['Action', 'Attack', 'Omen'], 5, kitsune),
        ('Litter', 'LITTER', ['Action'], 5, litter),
        ('MountainShrine', 'MOUNTAIN SHRINE', ['Action', 'Omen'], 0, mountain_shrine),
        ('Ninja', 'NINJA', ['Action', 'Attack', 'Shadow'], 4, ninja),
        ('Poet', 'POET', ['Action', 'Omen'], 4, poet),
        ('Rice', 'RICE', ['Treasure'], 7, rice),
        ('RiceBroker', 'RICE BROKER', ['Action'], 5, rice_broker),
        ('RiverShrine', 'RIVER SHRINE', ['Action', 'Omen'], 4, river_shrine),
        ('Riverboat', 'RIVERBOAT', ['Action', 'Duration'], 3, riverboat),
        ('Ronin', 'RONIN', ['Action', 'Shadow'], 5, ronin),
        ('RootCellar', 'ROOT CELLAR', ['Action'], 3, root_cellar),
        ('RusticVillage', 'RUSTIC VILLAGE', ['Action', 'Omen'], 4, rustic_village),
        ('Samurai', 'SAMURAI', ['Action', 'Duration', 'Attack'], 6, samurai),
        ('SnakeWitch', 'SNAKE WITCH', ['Action', 'Attack'], 2, snake_witch),
        ('Tanuki', 'TANUKI', ['Action', 'Shadow'], 5, tanuki),
        ('TeaHouse', 'TEA HOUSE', ['Action', 'Omen'], 5, tea_house),
        ('Artisan', 'ARTISAN', ['Action'], 6, artisan),
        ('Harbinger', 'HARBINGER', ['Action'], 3, harbinger),
        ('Merchant', 'MERCHANT', ['Action'], 3, merchant),
        ('Poacher', 'POACHER', ['Action'], 4, poacher),
    ]
    E = [
        ('Amass', 'AMASS', ['Event'], 2, amass),
        ('Asceticism', 'ASCETICISM', ['Event'], 2, asceticism),
        ('Continue', 'CONTINUE', ['Event'], 0, continue_),
        ('Credit', 'CREDIT', ['Event'], 2, credit),
        ('Foresight', 'FORESIGHT', ['Event'], 2, foresight),
        ('Gather', 'GATHER', ['Event'], 7, gather),
        ('Kintsugi', 'KINTSUGI', ['Event'], 3, kintsugi),
        ('Practice', 'PRACTICE', ['Event'], 3, practice),
        ('ReceiveTribute', 'RECEIVE TRIBUTE', ['Event'], 5, receive_tribute),
        ('SeaTrade', 'SEA TRADE', ['Event'], 4, sea_trade),
    ]
    PR = [
        ('ApproachingArmy', 'APPROACHING ARMY', ['Prophecy'], 0, approaching_army),
        ('BidingTime', 'BIDING TIME', ['Prophecy'], 0, biding_time),
        ('Bureaucracy', 'BUREAUCRACY', ['Prophecy'], 0, bureaucracy),
        ('DivineWind', 'DIVINE WIND', ['Prophecy'], 0, divine_wind),
        ('Enlightenment', 'ENLIGHTENMENT', ['Prophecy'], 0, enlightenment),
        ('FlourishingTrade', 'FLOURISHING TRADE', ['Prophecy'], 0, flourishing_trade),
        ('GoodHarvest', 'GOOD HARVEST', ['Prophecy'], 0, good_harvest),
        ('GreatLeader', 'GREAT LEADER', ['Prophecy'], 0, great_leader),
        ('Growth', 'GROWTH', ['Prophecy'], 0, growth),
        ('HarshWinter', 'HARSH WINTER', ['Prophecy'], 0, harsh_winter),
        ('KindEmperor', 'KIND EMPEROR', ['Prophecy'], 0, kind_emperor),
        ('Panic', 'PANIC', ['Prophecy'], 0, panic),
        ('Progress', 'PROGRESS', ['Prophecy'], 0, progress),
        ('RapidExpansion', 'RAPID EXPANSION', ['Prophecy'], 0, rapid_expansion),
        ('Sickness', 'SICKNESS', ['Prophecy'], 0, sickness),
    ]
    return K, E, PR


# Debt costs (a card that costs Debt and no coins has cost 0 in the card list)
DEBT = {'Artist': 8, 'Daimyo': 6, 'MountainShrine': 5, 'Continue': 8}
