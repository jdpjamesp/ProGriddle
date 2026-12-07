"""The pictures of the 14 later kingdom cards, in the same woodcut style as pictures.py (which imports CARDS_LATER and adds it to CARDS).
Each function draws both sizes: the table picture (48 x 28) has fewer and thicker shapes, the zoom picture (112 x 72) has the detail."""
from pic import rect, ellipse, disc, poly, capsule, minus, union


def later(h):
    """Binds the scene helpers of pictures.py, which cannot be imported from here without a circle."""
    sky, hills, interior = h

    def wall(p):
        # at table size an interior is a flat wall, so that the one object reads
        if p.big:
            interior(p)
        else:
            p.band(0, p.h, 'J')
            p.band(0, 2, 'X')

    def flame(p, x, y):
        p.set(x, y, 'N')
        p.set(x, y + 1, 'O')
        if p.big:
            p.obj(ellipse(x + 0.5, y + 0.5, 2, 3), ('N', 'N', 'O'), outline=False)

    def gardens(p):
        w, h_, big = p.w, p.h, p.big
        sky(p, int(h_ * 0.42))
        # the far wall with its gate
        p.obj(rect(-1, h_ * 0.28, w + 2, h_ * 0.22), 'stone')
        if big:
            for x in range(4, w, 12):
                p.line((x, h_ * 0.30), (x, h_ * 0.38), 'M')
        gate = union(rect(w * 0.43, h_ * 0.26, w * 0.14, h_ * 0.24), ellipse(w * 0.5, h_ * 0.27, w * 0.07, h_ * 0.1))
        p.obj(gate, ('H', 'I', 'J'))
        p.line((w * 0.5, h_ * 0.2), (w * 0.5, h_ * 0.48), 'J')
        # the path and the hedges in rows
        p.obj(rect(-1, h_ * 0.5, w + 2, h_ * 0.52), 'straw', outline=False)
        for y, inset in ((0.56, 0.02), (0.76, 0.0)):
            for x0 in (inset, 0.68):
                hedge = rect(w * x0, h_ * y, w * 0.31, h_ * 0.14)
                p.obj(hedge, 'leaf')
                for k in range(3):
                    p.obj(disc(w * (x0 + 0.05 + 0.1 * k), h_ * y, w * 0.04), 'leaf')
        # the fountain in the middle
        p.obj(ellipse(w * 0.5, h_ * 0.82, w * 0.14, h_ * 0.09), 'stone')
        p.fill(ellipse(w * 0.5, h_ * 0.81, w * 0.1, h_ * 0.05), 'V')
        p.obj(rect(w * 0.48, h_ * 0.64, w * 0.04, h_ * 0.16), 'stone', outline=big)
        for dx, dy in ((0, 0.52), (-0.05, 0.58), (0.05, 0.58), (-0.08, 0.68), (0.08, 0.68)):
            p.set(w * (0.5 + dx), h_ * dy, 'U')
            if big:
                p.set(w * (0.5 + dx), h_ * dy + 1, 'V')
        if big:
            for x, y, ch in ((10, 38, 'S'), (24, 40, 'N'), (86, 39, 'S'), (100, 41, 'N'), (14, 53, 'N'), (96, 54, 'S')):
                p.obj(disc(x, y, 1.6), ('Q', 'S', 'T') if ch == 'S' else ('N', 'N', 'O'), outline=False)

    def feast(p):
        w, h_, big = p.w, p.h, p.big
        wall(p)
        # the table with its cloth
        p.obj(rect(-1, h_ * 0.7, w + 2, h_ * 0.32), 'red')
        p.fill(rect(0, h_ * 0.7, w, 1 if not big else 3), 'B')
        # the platter and the roast with a bone
        p.obj(ellipse(w * 0.46, h_ * 0.72, w * 0.28, h_ * 0.11), 'silver')
        roast = ellipse(w * 0.45, h_ * 0.56, w * 0.18, h_ * 0.18)
        p.obj(roast, ('H', 'R', 'J'))
        if big:
            p.hatch(roast, 'J', step=5, where=lambda x, y: y > h_ * 0.6)
        p.obj(capsule((w * 0.58, h_ * 0.5), (w * 0.67, h_ * 0.36), 1 if not big else 2.2), 'paper')
        p.obj(disc(w * 0.68, h_ * 0.34, 1.5 if not big else 3.5), 'paper')
        # the candle
        p.obj(rect(w * 0.1, h_ * 0.32, 3 if not big else 6, h_ * 0.38), 'paper')
        flame(p, w * 0.1 + (1 if not big else 2), h_ * (0.22 if not big else 0.23))
        p.obj(ellipse(w * 0.1 + (1.5 if not big else 3), h_ * 0.72, 4 if not big else 8, h_ * 0.05), 'gold')
        # the cup
        p.obj(poly([(w * 0.76, h_ * 0.38), (w * 0.9, h_ * 0.38), (w * 0.86, h_ * 0.55), (w * 0.8, h_ * 0.55)]), 'gold')
        p.obj(rect(w * 0.82, h_ * 0.55, w * 0.02 + 1, h_ * 0.14), 'gold', outline=big)
        p.obj(ellipse(w * 0.83, h_ * 0.71, w * 0.06, h_ * 0.035), 'gold')
        # grapes
        r = 1.5 if not big else 3.2
        for dx, dy in ((0, 0), (1.7, 0), (3.4, 0), (0.85, 1.5), (2.55, 1.5), (1.7, 3)):
            p.obj(disc(w * 0.2 + dx * r * 0.9, h_ * 0.7 + dy * r * 0.8, r), ('U', 'V', 'W'), outline=big)

    def throne_room(p):
        w, h_, big = p.w, p.h, p.big
        p.band(0, h_, 'M')
        if big:
            for y in range(6, h_, 10):
                p.band(y, y + 1, 'X')
        # the two red curtains, tied back
        for flip in (False, True):
            def fx(v):
                return w - w * v if flip else w * v
            curtain = poly([(fx(-0.02), -1), (fx(0.3), -1), (fx(0.2), h_ * 0.34), (fx(0.1), h_ * 0.52),
                            (fx(0.18), h_ * 0.9), (fx(-0.02), h_ * 0.9)])
            p.obj(curtain, 'red')
            if big:
                for v in (0.05, 0.12, 0.2):
                    p.line((fx(v), 2), (fx(v * 0.5), h_ * 0.44), 'T')
            p.obj(capsule((fx(0.02), h_ * 0.52), (fx(0.11), h_ * 0.52), 0.8 if not big else 2), 'gold')
        # the dais
        p.obj(rect(w * 0.18, h_ * 0.84, w * 0.64, h_ * 0.2), 'stone')
        p.obj(rect(w * 0.26, h_ * 0.74, w * 0.48, h_ * 0.1), 'stone')
        # the throne
        back = union(rect(w * 0.38, h_ * 0.18, w * 0.24, h_ * 0.38), ellipse(w * 0.5, h_ * 0.19, w * 0.12, h_ * 0.11))
        p.obj(back, 'gold')
        p.obj(rect(w * 0.42, h_ * 0.22, w * 0.16, h_ * 0.3), 'red', outline=big)
        p.obj(rect(w * 0.35, h_ * 0.52, w * 0.3, h_ * 0.1), 'red')
        p.obj(rect(w * 0.36, h_ * 0.62, w * 0.05, h_ * 0.13), 'gold')
        p.obj(rect(w * 0.59, h_ * 0.62, w * 0.05, h_ * 0.13), 'gold')
        for x in (0.34, 0.66):
            p.obj(disc(w * x, h_ * 0.45, 1.6 if not big else 3.5), 'gold')
        p.obj(disc(w * 0.5, h_ * 0.1, 1.5 if not big else 3.5), 'gold')

    def witch(p):
        w, h_, big = p.w, p.h, p.big
        p.band(0, h_, 'X')
        if big:
            for x, y in ((10, 8), (30, 14), (96, 10), (78, 6), (104, 30), (6, 34)):
                p.set(x, y, 'K')
            p.obj(minus(disc(18, 18, 9), disc(22, 15, 8)), ('N', 'N', 'O'), outline=False)
        p.obj(rect(-1, h_ * 0.86, w + 2, h_ * 0.16), 'dusk')
        # the fire under the pot
        for fx, tall in ((0.36, 0.14), (0.46, 0.18), (0.56, 0.13), (0.64, 0.1)):
            p.obj(poly([(w * fx - w * 0.05, h_ * 0.92), (w * fx, h_ * (0.92 - tall)), (w * fx + w * 0.05, h_ * 0.92)]), ('N', 'O', 'S'), outline=False)
        # the cauldron
        pot = ellipse(w * 0.48, h_ * 0.6, w * 0.24, h_ * 0.25)
        p.obj(pot, 'iron')
        p.obj(ellipse(w * 0.48, h_ * 0.4, w * 0.24, h_ * 0.08), 'iron')
        p.fill(ellipse(w * 0.48, h_ * 0.4, w * 0.2, h_ * 0.055), 'F')
        for x, y, r in ((0.4, 0.34, 0.035), (0.52, 0.3, 0.045), (0.46, 0.2, 0.028), (0.56, 0.12, 0.022)):
            p.obj(disc(w * x, h_ * y, max(1.2, w * r)), ('E', 'F', 'G'), outline=big)
        for x in (0.34, 0.62):
            p.obj(rect(w * x, h_ * 0.82, 2 if not big else 5, h_ * 0.1), 'iron')
        # the pointed hat hung on the handle
        hat = poly([(w * 0.76, h_ * 0.5), (w * 0.86, h_ * 0.14), (w * 0.95, h_ * 0.2), (w * 0.9, h_ * 0.24), (w * 0.94, h_ * 0.52)])
        p.obj(hat, ('V', 'W', 'X'))
        p.obj(ellipse(w * 0.85, h_ * 0.54, w * 0.14, h_ * 0.07), ('V', 'W', 'X'))
        p.fill(rect(w * 0.79, h_ * 0.46, w * 0.13, 1 if not big else 3), 'O')
        p.line((w * 0.7, h_ * 0.42), (w * 0.76, h_ * 0.52), 'L')

    def library(p):
        w, h_, big = p.w, p.h, p.big
        p.band(0, h_, 'J')
        shelf_h = h_ * 0.3
        colours = ('red', 'water', 'leaf', 'gold', 'cloth', 'copper')
        n = 0
        for row in range(3 if big else 2):
            base = (row + 1) * shelf_h
            x = 2.0
            while x < w - 3:
                bw = (5, 4, 6, 4, 5)[n % 5] if big else (4, 3, 3)[n % 3]
                tall = shelf_h * (0.78, 0.66, 0.85, 0.7)[n % 4]
                p.obj(rect(x, base - tall, bw - 1, tall), colours[(n * 5 + row) % 6])
                if big:
                    p.fill(rect(x, base - tall + 3, bw - 1, 1), 'O')
                x += bw + (1 if n % 7 == 3 else 0)
                n += 1
            p.obj(rect(-1, base, w + 2, 1 if not big else 2), 'wood')
        # the ladder
        for x in (0.7, 0.84):
            p.obj(capsule((w * x, h_ * 1.0), (w * (x + 0.05), -2), 0.7 if not big else 1.3), 'wood')
        for k in range(1, 5 if not big else 8):
            t = k / (5 if not big else 8)
            y = h_ * (1.0 - t)
            p.line((w * (0.7 + 0.05 * t), y), (w * (0.84 + 0.05 * t), y), 'H', 1 if not big else 2)
        # the open book on its stand
        p.obj(rect(w * 0.27, h_ * 0.76, w * 0.05, h_ * 0.26), 'darkwood')
        p.obj(poly([(w * 0.08, h_ * 0.6), (w * 0.3, h_ * 0.68), (w * 0.52, h_ * 0.6), (w * 0.52, h_ * 0.74), (w * 0.3, h_ * 0.82), (w * 0.08, h_ * 0.74)]), 'paper')
        p.line((w * 0.3, h_ * 0.68), (w * 0.3, h_ * 0.8), 'A')
        if big:
            for k in range(3):
                p.line((w * 0.12, h_ * (0.65 + 0.035 * k)), (w * 0.26, h_ * (0.7 + 0.035 * k)), 'M')
                p.line((w * 0.34, h_ * (0.7 + 0.035 * k)), (w * 0.48, h_ * (0.65 + 0.035 * k)), 'M')

    def bureaucrat(p):
        w, h_, big = p.w, p.h, p.big
        wall(p)
        p.obj(rect(-1, h_ * 0.72, w + 2, h_ * 0.3), 'wood')
        if big:
            p.hatch(rect(0, h_ * 0.78, w, h_ * 0.22), 'J', step=6, slope=0)
        # two stacks of paper
        for x0, count, lean in ((0.06, 8, 0.006), (0.3, 5, -0.008)):
            for k in range(count if big else count // 2 + 1):
                th = h_ * (0.07 if big else 0.1)
                p.obj(rect(w * (x0 + lean * (k % 3)), h_ * 0.72 - (k + 1) * th, w * 0.2, th - 1), 'paper')
        # the seal stamp, big and red
        p.obj(ellipse(w * 0.74, h_ * 0.7, w * 0.15, h_ * 0.08), ('Q', 'S', 'T'))
        p.obj(rect(w * 0.66, h_ * 0.5, w * 0.16, h_ * 0.16), 'darkwood')
        p.obj(rect(w * 0.71, h_ * 0.28, w * 0.06, h_ * 0.22), 'wood')
        p.obj(disc(w * 0.74, h_ * 0.22, w * 0.07), ('Q', 'S', 'T'))
        # a sheet with a seal on it and a quill
        p.obj(poly([(w * 0.42, h_ * 0.74), (w * 0.62, h_ * 0.72), (w * 0.64, h_ * 0.9), (w * 0.44, h_ * 0.92)]), 'paper')
        p.obj(disc(w * 0.57, h_ * 0.84, 1.5 if not big else 4), 'red', outline=big)
        if big:
            for k in range(3):
                p.line((w * 0.45, h_ * (0.77 + 0.04 * k)), (w * 0.53, h_ * (0.763 + 0.04 * k)), 'M')
            p.obj(capsule((w * 0.9, h_ * 0.68), (w * 0.97, h_ * 0.3), 1.8), 'cloth')
            p.obj(rect(w * 0.87, h_ * 0.64, w * 0.07, h_ * 0.09), 'iron')

    def thief(p):
        w, h_, big = p.w, p.h, p.big
        p.band(0, h_, 'X')
        if big:
            for x in range(0, w, 14):
                p.band(0, h_, 'M', x, x + 1)
        # the head and hood behind the sack
        p.obj(ellipse(w * 0.5, h_ * 0.38, w * 0.2, h_ * 0.34), 'dusk')
        face = ellipse(w * 0.5, h_ * 0.42, w * 0.14, h_ * 0.24)
        p.obj(face, ('H', 'H', 'I'))
        mask = rect(w * 0.36, h_ * 0.3, w * 0.28, h_ * 0.14)
        p.obj(mask, ('M', 'X', 'X'), light=False)
        for x in (0.44, 0.56):
            p.fill(rect(w * x - (1 if not big else 2), h_ * 0.35, 2 if not big else 4, 1 if not big else 3), 'B')
            p.set(w * x, h_ * 0.35 + (0 if not big else 1), 'A')
        # the sack of coins
        sack = union(ellipse(w * 0.5, h_ * 0.86, w * 0.3, h_ * 0.28), poly([(w * 0.36, h_ * 0.62), (w * 0.64, h_ * 0.62), (w * 0.7, h_ * 0.8), (w * 0.3, h_ * 0.8)]))
        p.obj(sack, 'wood')
        if big:
            p.hatch(sack, 'J', step=5, where=lambda x, y: y > h_ * 0.82)
        p.obj(disc(w * 0.5, h_ * 0.84, 3 if not big else 8), 'gold')
        # fingers over the top of the sack
        for x in (0.34, 0.66):
            for k in range(3):
                p.obj(rect(w * x - (3 if not big else 7) + k * (2 if not big else 5), h_ * 0.6, 2 if not big else 4, h_ * 0.1), ('H', 'H', 'I'), outline=big)
        # coins spilled
        for x, y in ((0.1, 0.9), (0.18, 0.95), (0.86, 0.92), (0.92, 0.84)):
            p.obj(ellipse(w * x, h_ * y, 2.5 if not big else 5, 1.5 if not big else 3), 'gold')

    def spy(p):
        w, h_, big = p.w, p.h, p.big
        p.band(0, h_, 'J')
        if big:
            for y in range(0, h_, 9):
                p.band(y, y + 1, 'X')
                for x in range((y // 9 % 2) * 8, w, 16):
                    p.band(y, y + 9, 'X', x, x + 1)
        # the round window on the night
        cx, cy, r = w * 0.5, h_ * 0.48, h_ * 0.46
        p.obj(disc(cx, cy, r), 'stone')
        p.obj(disc(cx, cy, r - (2 if not big else 5)), ('W', 'W', 'X'), outline=True, light=False)
        p.obj(minus(disc(cx + r * 0.4, cy - r * 0.4, r * 0.2), disc(cx + r * 0.52, cy - r * 0.48, r * 0.18)), ('N', 'N', 'O'), outline=False)
        for x, y in ((-0.5, -0.45), (-0.15, -0.65), (0.55, 0.3), (-0.65, 0.1)):
            p.set(cx + x * r, cy + y * r, 'B')
        # the spyglass, pointing out of it towards us
        p.obj(capsule((w * 0.12, h_ * 0.94), (w * 0.34, h_ * 0.74), 2 if not big else 5), 'wood')
        p.obj(capsule((w * 0.32, h_ * 0.76), (w * 0.52, h_ * 0.58), 2.6 if not big else 6.5), 'gold')
        p.obj(disc(w * 0.55, h_ * 0.55, 3.5 if not big else 9), 'gold')
        p.fill(disc(w * 0.55, h_ * 0.55, 2 if not big else 6), 'V')
        p.set(w * 0.53, h_ * 0.52, 'B')
        if big:
            p.set(w * 0.53 + 1, h_ * 0.52, 'U'); p.set(w * 0.53, h_ * 0.52 + 1, 'U')
            p.obj(capsule((w * 0.31, h_ * 0.77), (w * 0.34, h_ * 0.74), 6), 'copper')

    def mine(p):
        w, h_, big = p.w, p.h, p.big
        sky(p, int(h_ * 0.5))
        rock = poly([(-1, h_ * 0.34), (w * 0.22, h_ * 0.06), (w * 0.5, h_ * 0.16), (w * 0.72, h_ * 0.02), (w + 1, h_ * 0.3), (w + 1, h_ + 1), (-1, h_ + 1)])
        p.obj(rock, 'stone')
        if big:
            p.hatch(rock, 'M', step=7, where=lambda x, y: y > h_ * 0.62 or x > w * 0.8)
        # the mouth with its timbers
        p.obj(rect(w * 0.18, h_ * 0.34, w * 0.4, h_ * 0.5), ('X', 'X', 'A'), light=False)
        for x in (0.15, 0.56):
            p.obj(rect(w * x, h_ * 0.32, w * 0.06, h_ * 0.52), 'wood')
        p.obj(rect(w * 0.12, h_ * 0.26, w * 0.54, h_ * 0.1), 'wood')
        # the rails and the cart of ore
        p.obj(rect(-1, h_ * 0.84, w + 2, h_ * 0.18), 'darkwood')
        p.fill(rect(0, h_ * 0.86, w, 1 if not big else 2), 'L')
        if big:
            for x in range(4, w, 10):
                p.fill(rect(x, h_ * 0.9, 4, 3), 'J')
        for x, y in ((0.5, 0.52), (0.62, 0.48), (0.73, 0.53), (0.56, 0.56), (0.68, 0.57)):
            p.obj(disc(w * x, h_ * y, 2.2 if not big else 5), 'gold' if x in (0.62, 0.56) else 'copper')
        p.obj(poly([(w * 0.42, h_ * 0.58), (w * 0.82, h_ * 0.58), (w * 0.77, h_ * 0.78), (w * 0.47, h_ * 0.78)]), 'iron')
        for x in (0.52, 0.72):
            p.obj(disc(w * x, h_ * 0.8, 2 if not big else 5), 'iron')
            p.set(w * x, h_ * 0.8, 'K')
        # the lantern on a post
        p.line((w * 0.9, h_ * 0.4), (w * 0.9, h_ * 0.84), 'J', 1)
        p.obj(rect(w * 0.9 - (2 if not big else 4), h_ * 0.4, 4 if not big else 9, h_ * 0.16), ('N', 'N', 'O'))
        p.fill(rect(w * 0.9 - (2 if not big else 5), h_ * 0.38, 5 if not big else 11, 1 if not big else 2), 'X')

    def moneylender(p):
        w, h_, big = p.w, p.h, p.big
        wall(p)
        p.obj(rect(-1, h_ * 0.8, w + 2, h_ * 0.22), 'wood')
        # the scale: a post, a beam that tips towards the coins, two pans
        p.obj(rect(w * 0.37, h_ * 0.18, 2 if not big else 4, h_ * 0.62), 'gold')
        p.obj(ellipse(w * 0.38, h_ * 0.8, w * 0.09, h_ * 0.05), 'gold')
        p.obj(capsule((w * 0.14, h_ * 0.32), (w * 0.62, h_ * 0.16), 0.7 if not big else 1.6), 'gold')
        p.obj(disc(w * 0.38, h_ * 0.2, 2 if not big else 5), 'gold')
        for px, py, bar in ((0.14, 0.64, 0.32), (0.62, 0.48, 0.16)):
            p.line((w * px, h_ * bar), (w * px - w * 0.09, h_ * py), 'K')
            p.line((w * px, h_ * bar), (w * px + w * 0.09, h_ * py), 'K')
            p.obj(poly([(w * px - w * 0.12, h_ * py), (w * px + w * 0.12, h_ * py), (w * px + w * 0.07, h_ * (py + 0.09)), (w * px - w * 0.07, h_ * (py + 0.09))]), 'silver')
        for dx, dy in ((-0.05, 0.59), (0.04, 0.59), (0.0, 0.52)):
            p.obj(ellipse(w * (0.14 + dx), h_ * dy, 2.5 if not big else 6, 1.5 if not big else 3.5), 'gold')
        p.obj(ellipse(w * 0.62, h_ * 0.44, 2.5 if not big else 6, 1.5 if not big else 3.5), 'copper')
        # the ledger
        p.obj(rect(w * 0.7, h_ * 0.56, w * 0.26, h_ * 0.28), 'red')
        p.obj(rect(w * 0.72, h_ * 0.6, w * 0.22, h_ * 0.2), 'paper', outline=big)
        if big:
            for k in range(4):
                p.line((w * 0.74, h_ * (0.63 + 0.045 * k)), (w * 0.92, h_ * (0.63 + 0.045 * k)), 'M')
            p.line((w * 0.86, h_ * 0.61), (w * 0.86, h_ * 0.78), 'S')

    def festival(p):
        w, h_, big = p.w, p.h, p.big
        sky(p, int(h_ * 0.74))
        p.obj(rect(-1, h_ * 0.78, w + 2, h_ * 0.24), 'leaf')
        # the maypole with its ribbons
        top = (w * 0.34, h_ * 0.12)
        for end, ch in (((0.06, 0.86), 'S'), ((0.18, 0.9), 'V'), ((0.5, 0.9), 'O'), ((0.62, 0.84), 'S')):
            p.line(top, (w * end[0], h_ * end[1]), ch, 1 if not big else 2)
        p.obj(rect(w * 0.33, h_ * 0.12, 2 if not big else 4, h_ * 0.74), 'wood')
        p.obj(disc(w * 0.35, h_ * 0.1, 2 if not big else 4.5), 'gold')
        # bunting across the top
        n = 7 if not big else 11
        for i in range(n):
            x0, x1 = w * i / n, w * (i + 1) / n
            sag = 0.08 * (1 - ((i + 0.5) / n - 0.5) ** 2 * 4)
            y = h_ * (0.02 + sag)
            p.line((x0, y), (x1, y), 'A')
            p.obj(poly([(x0 + 1, y + 1), (x1 - 1, y + 1), ((x0 + x1) / 2, y + h_ * 0.15)]), ('red', 'water', 'gold')[i % 3], outline=big)
        # the drum with two sticks
        p.obj(rect(w * 0.64, h_ * 0.62, w * 0.3, h_ * 0.24), 'red')
        p.obj(ellipse(w * 0.79, h_ * 0.86, w * 0.15, h_ * 0.06), 'gold')
        p.obj(rect(w * 0.64, h_ * 0.62, w * 0.3, h_ * 0.04), 'gold', outline=False)
        p.obj(ellipse(w * 0.79, h_ * 0.62, w * 0.15, h_ * 0.07), 'paper')
        for k in range(4):
            x = w * (0.65 + 0.07 * k)
            p.line((x, h_ * 0.66), (x + w * 0.035, h_ * 0.84), 'N')
        for a, b in (((0.62, 0.4), (0.76, 0.58)), ((0.96, 0.42), (0.82, 0.58))):
            p.obj(capsule((w * a[0], h_ * a[1]), (w * b[0], h_ * b[1]), 0.6 if not big else 1.2), 'wood', outline=big)
            p.obj(disc(w * a[0], h_ * a[1], 1.2 if not big else 3), 'paper', outline=big)

    def laboratory(p):
        w, h_, big = p.w, p.h, p.big
        wall(p)
        p.obj(rect(-1, h_ * 0.78, w + 2, h_ * 0.24), 'wood')
        # the glow round the middle flask
        for y in range(h_):
            for x in range(w):
                d = ((x - w * 0.46) / (w * 0.24)) ** 2 + ((y - h_ * 0.56) / (h_ * 0.36)) ** 2
                if d < 1 and (x + y) % 2 == 0:
                    p.set(x, y, 'G')

        def flask(fx, r, liquid):
            cx, cy, rad = w * fx, h_ * 0.78 - h_ * r, h_ * r
            neck = rect(cx - rad * 0.28, cy - rad * 1.7, rad * 0.56 + 1, rad)
            p.obj(neck, ('B', 'C', 'D'))
            p.obj(disc(cx, cy, rad), ('B', 'C', 'D'))
            p.fill([q for q in disc(cx, cy, rad - (1 if not big else 2)) if q[1] > cy - rad * 0.15], liquid)
            p.set(cx - rad * 0.5, cy - rad * 0.4, 'B')
            p.obj(rect(cx - rad * 0.38, cy - rad * 1.82, rad * 0.76 + 1, 1 if not big else 3), 'wood', outline=big)

        flask(0.14, 0.17, 'S')
        flask(0.46, 0.24, 'E')
        for x, y in ((0.44, 0.18), (0.49, 0.1), (0.45, 0.04)):
            p.set(w * x, h_ * y, 'E')
            if big:
                p.obj(disc(w * x, h_ * y + 1, 1.8), ('E', 'E', 'F'), outline=False)
        # the glass coil
        for k in range(4):
            y = h_ * (0.34 + 0.1 * k)
            p.obj(ellipse(w * 0.74, y, w * 0.09, h_ * 0.045), ('B', 'C', 'D'), outline=big)
            p.fill(ellipse(w * 0.74, y, w * 0.05, h_ * 0.012), 'J')
        p.line((w * 0.52, h_ * 0.34), (w * 0.66, h_ * 0.32), 'C', 1 if not big else 2)
        p.line((w * 0.8, h_ * 0.66), (w * 0.9, h_ * 0.62), 'C', 1 if not big else 2)
        flask(0.92, 0.1, 'V')

    def chapel(p):
        w, h_, big = p.w, p.h, p.big
        sky(p, int(h_ * 0.66))
        hills(p, int(h_ * 0.66))
        p.obj(rect(-1, h_ * 0.86, w + 2, h_ * 0.16), 'leaf')
        # the nave and the bell turret
        p.obj(rect(w * 0.3, h_ * 0.46, w * 0.4, h_ * 0.42), 'stone')
        p.obj(poly([(w * 0.26, h_ * 0.47), (w * 0.5, h_ * 0.24), (w * 0.74, h_ * 0.47)]), 'roof')
        p.obj(rect(w * 0.43, h_ * 0.1, w * 0.14, h_ * 0.2), 'stone')
        p.obj(poly([(w * 0.41, h_ * 0.11), (w * 0.5, h_ * 0.0), (w * 0.59, h_ * 0.11)]), 'roof')
        # the one bell
        p.fill(union(rect(w * 0.46, h_ * 0.17, w * 0.08, h_ * 0.12), ellipse(w * 0.5, h_ * 0.17, w * 0.04, h_ * 0.04)), 'X')
        p.obj(poly([(w * 0.475, h_ * 0.24), (w * 0.49, h_ * 0.18), (w * 0.51, h_ * 0.18), (w * 0.525, h_ * 0.24)]), 'gold', outline=False)
        # the door with a candle in it
        door = union(rect(w * 0.44, h_ * 0.66, w * 0.12, h_ * 0.22), ellipse(w * 0.5, h_ * 0.66, w * 0.06, h_ * 0.08))
        p.obj(door, ('X', 'X', 'A'), light=False)
        p.fill(rect(w * 0.49, h_ * 0.76, 1 if not big else 3, h_ * 0.12), 'B')
        flame(p, w * 0.49 + (0 if not big else 1), h_ * (0.68 if not big else 0.7))
        # windows
        for x in (0.35, 0.65):
            p.obj(union(rect(w * x - (1 if not big else 3), h_ * 0.6, 3 if not big else 7, h_ * 0.16), ellipse(w * x, h_ * 0.6, 1.5 if not big else 3.5, h_ * 0.05)), ('N', 'O', 'P'), outline=big)
        # trees
        for x, r in ((0.12, 0.09), (0.86, 0.11)):
            p.obj(rect(w * x - 1, h_ * 0.72, 2 if not big else 3, h_ * 0.16), 'wood')
            p.obj(ellipse(w * x, h_ * 0.62, w * r, h_ * 0.18), 'leaf')

    def adventurer(p):
        w, h_, big = p.w, p.h, p.big
        sky(p, int(h_ * 0.55))
        hills(p, int(h_ * 0.55))
        p.obj(rect(-1, h_ * 0.7, w + 2, h_ * 0.32), 'straw')
        # the pack with its rolled blanket
        p.obj(union(rect(w * 0.07, h_ * 0.38, w * 0.28, h_ * 0.46), ellipse(w * 0.21, h_ * 0.39, w * 0.14, h_ * 0.1)), 'wood')
        p.obj(capsule((w * 0.1, h_ * 0.24), (w * 0.32, h_ * 0.24), h_ * 0.08), 'red')
        p.obj(rect(w * 0.11, h_ * 0.58, w * 0.2, h_ * 0.18), ('H', 'I', 'J'))
        for x in (0.14, 0.28):
            p.fill(rect(w * x, h_ * 0.34, 1 if not big else 3, h_ * 0.28), 'J')
            p.set(w * x + (0 if not big else 1), h_ * 0.6, 'O')
        # the coil of rope
        for r in (1.0, 0.62):
            p.obj(minus(ellipse(w * 0.43, h_ * 0.84, w * 0.1 * r, h_ * 0.12 * r), ellipse(w * 0.43, h_ * 0.84, w * 0.1 * r - (1.5 if not big else 3), h_ * 0.12 * r - (1 if not big else 2.5))), 'straw')
        # the map with a red cross
        sheet = poly([(w * 0.52, h_ * 0.44), (w * 0.94, h_ * 0.38), (w * 0.98, h_ * 0.84), (w * 0.56, h_ * 0.9)])
        p.obj(sheet, ('B', 'B', 'K'))
        dash = [(0.6, 0.78), (0.65, 0.7), (0.72, 0.72), (0.76, 0.63), (0.8, 0.57)]
        for a, b in zip(dash, dash[1:]):
            mx, my = (a[0] + b[0]) / 2, (a[1] + b[1]) / 2
            p.line((w * a[0], h_ * a[1]), (w * mx, h_ * my), 'J')
        c = (w * 0.85, h_ * 0.52)
        s = 2.2 if not big else 5
        for a, b in (((-s, -s), (s, s)), ((-s, s), (s, -s))):
            p.line((c[0] + a[0], c[1] + a[1]), (c[0] + b[0], c[1] + b[1]), 'S', 2 if big else 1)
        if big:
            p.obj(poly([(w * 0.6, h_ * 0.56), (w * 0.64, h_ * 0.48), (w * 0.68, h_ * 0.56)]), 'stone', outline=False)
            p.line((w * 0.86, h_ * 0.7), (w * 0.93, h_ * 0.69), 'V')
            p.line((w * 0.87, h_ * 0.74), (w * 0.94, h_ * 0.73), 'V')

    return [
        ('Gardens', 'GARDENS', ['Victory'], 4, gardens),
        ('Feast', 'FEAST', ['Action'], 4, feast),
        ('ThroneRoom', 'THRONE ROOM', ['Action'], 4, throne_room),
        ('Witch', 'WITCH', ['Action', 'Attack'], 5, witch),
        ('Library', 'LIBRARY', ['Action'], 5, library),
        ('Bureaucrat', 'BUREAUCRAT', ['Action', 'Attack'], 4, bureaucrat),
        ('Thief', 'THIEF', ['Action', 'Attack'], 4, thief),
        ('Spy', 'SPY', ['Action', 'Attack'], 4, spy),
        ('Mine', 'MINE', ['Action'], 5, mine),
        ('Moneylender', 'MONEYLENDER', ['Action'], 4, moneylender),
        ('Festival', 'FESTIVAL', ['Action'], 5, festival),
        ('Laboratory', 'LABORATORY', ['Action'], 5, laboratory),
        ('Chapel', 'CHAPEL', ['Action'], 2, chapel),
        ('Adventurer', 'ADVENTURER', ['Action'], 6, adventurer),
    ]
