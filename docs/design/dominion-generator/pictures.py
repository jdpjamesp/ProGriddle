"""The 17 card pictures, each drawn twice: the table picture (48 x 28) and the zoom picture (112 x 72).

Both are drawn from one composition, but the small one leaves out the small details and thickens the
shapes so its silhouette reads at 1x (it is not a shrunk copy)."""
from pic import Pic, rect, ellipse, disc, poly, capsule, union, minus

SMALL = (48, 28)
LARGE = (112, 72)


def sky(p, horizon, far=True):
    """The day sky: paper pale at the top, a dithered row, then the far colour; a woodcut sky is flat."""
    p.band(0, horizon, 'C')
    if far:
        p.dither_row(horizon - 1, 'D', 0)


def hills(p, y, mat='farleaf', bumps=((0.2, 0.25), (0.7, 0.3))):
    w, h = p.w, p.h
    m = rect(0, y, w, h - y)
    for fx, fr in bumps:
        m += ellipse(fx * w, y + 1, fr * w, (0.18 if p.big else 0.16) * h)
    p.obj(m, mat, outline=False)


def ground(p, y, mat='leaf'):
    m = rect(-1, y, p.w + 2, p.h - y + 1)
    p.obj(m, mat)
    if p.big:
        p.hatch(m, MAT_SHADE(mat), step=4, where=lambda x, yy: yy > y + 3)


def MAT_SHADE(mat):
    from pic import MAT
    return MAT[mat][2]


def interior(p, wall='darkwood'):
    """An inside wall: dark wood planks, dusk at the top corners."""
    p.band(0, p.h, 'J')
    step = 6 if p.big else 4
    for x in range(0, p.w, step * 2):
        for y in range(p.h):
            p.set(x, y, 'X')
    if p.big:
        for y in range(0, p.h, 3):
            for x in range(p.w):
                if (x // (step * 2) + y // 3) % 5 == 0 and x % (step * 2) not in (0,):
                    p.set(x, y, 'X') if (x + y) % 2 == 0 else None


# ======================================================================================================================
def copper(p):
    w, h = p.w, p.h
    p.band(0, h, 'X')
    # a cloth under the coin
    p.obj(poly([(0, h * 0.62), (w, h * 0.5), (w, h), (0, h)]), 'darkwood', outline=False)
    cx, cy, r = w * 0.5, h * 0.48, h * 0.36
    p.obj(ellipse(cx + (2 if p.big else 1), cy + (3 if p.big else 2), r * 1.12, r * 1.0), 'MXX', outline=False, light=False)
    rim = p.obj(ellipse(cx, cy, r * 1.12, r), 'copper')
    inner = ellipse(cx, cy, r * 1.12 - (4 if p.big else 2), r - (4 if p.big else 2))
    p.obj(inner, ('R', 'Q', 'R'), outline=False)
    # the stamp: a single tower
    if p.big:
        t = rect(cx - 5, cy - 9, 10, 18) + rect(cx - 8, cy - 12, 16, 4)
        for i in range(-8, 8, 4):
            t = minus(t, rect(cx + i + 2, cy - 12, 2, 2))
        p.obj(t, ('R', 'R', 'J'), outline=False)
        p.fill(rect(cx - 1, cy + 3, 3, 6), 'J')
        for (x, y) in inner:
            if (x - cx) ** 2 / (r * 1.12 - 4) ** 2 + (y - cy) ** 2 / (r - 4) ** 2 > 0.82 and (x + y) % 3 == 0:
                p.set(x, y, 'J')
        p.set(cx - r * 0.7, cy - r * 0.55, 'B')
        p.set(cx - r * 0.6, cy - r * 0.65, 'B')
    else:
        p.fill(rect(cx - 1, cy - 4, 3, 8), 'J')
        p.fill(rect(cx - 3, cy - 5, 7, 2), 'J')
        p.set(cx - r * 0.65, cy - r * 0.6, 'B')


def silver(p):
    w, h = p.w, p.h
    p.band(0, h, 'W')
    p.obj(poly([(0, h * 0.7), (w, h * 0.55), (w, h), (0, h)]), ('W', 'X', 'X'), outline=False, light=False)
    s = 1 if not p.big else 2.3
    for (fx, fy, k) in ((0.36, 0.52, 1.0), (0.64, 0.46, 1.0)):
        cx, cy, r = w * fx, h * fy, h * 0.33 * k
        p.obj(ellipse(cx + s, cy + s * 1.5, r, r), 'MXX', outline=False, light=False)
        p.obj(ellipse(cx, cy, r, r), 'silver')
        p.obj(ellipse(cx, cy, r - (4 if p.big else 2), r - (4 if p.big else 2)), ('K', 'K', 'L'), outline=False, light=False)
        if p.big:
            # a crescent moon stamp
            m = minus(disc(cx - 1, cy, 9), disc(cx + 4, cy - 2, 8))
            p.fill(m, 'M')
            p.line((cx - r * 0.7, cy - r * 0.25), (cx - r * 0.35, cy - r * 0.7), 'B')
        else:
            m = minus(disc(cx - 1, cy, 4), disc(cx + 1, cy - 1, 3.5))
            p.fill(m, 'M')
            p.set(cx - r * 0.6, cy - r * 0.55, 'B')
    if p.big:
        for x, y in ((14, 12), (98, 60), (90, 10)):
            p.set(x, y, 'U'); p.set(x - 1, y, 'V'); p.set(x + 1, y, 'V'); p.set(x, y - 1, 'V'); p.set(x, y + 1, 'V')


def gold(p):
    w, h = p.w, p.h
    p.band(0, h, 'T')
    p.obj(poly([(0, h * 0.68), (w, h * 0.6), (w, h), (0, h)]), ('T', 'X', 'X'), outline=False, light=False)
    # three coins in a stack, and one leaning on it
    big = p.big
    cw = w * 0.24
    ch = h * (0.13 if big else 0.14)
    x0 = w * 0.34
    base = h * 0.80
    n = 4 if big else 3
    for i in range(n):
        y = base - i * ch * 1.1
        p.obj(ellipse(x0, y, cw, ch), 'gold')
        if big:
            for x in range(int(x0 - cw + 2), int(x0 + cw - 1), 3):
                p.set(x, y + ch * 0.5, 'P')
    top = base - (n - 1) * ch * 1.1
    p.obj(ellipse(x0, top, cw - (3 if big else 1), ch - (2 if big else 1)), ('N', 'N', 'O'), outline=False, light=False)
    # the leaning coin with a crown stamp
    cx, cy, r = w * 0.68, h * 0.5, h * 0.34
    p.obj(ellipse(cx, cy, r * 0.86, r), 'gold')
    p.obj(ellipse(cx, cy, r * 0.86 - (4 if big else 2), r - (4 if big else 2)), ('O', 'O', 'P'), outline=False, light=False)
    if big:
        crown = poly([(cx - 10, cy + 6), (cx - 10, cy - 6), (cx - 5, cy - 1), (cx, cy - 9), (cx + 5, cy - 1), (cx + 10, cy - 6), (cx + 10, cy + 6)])
        p.fill(crown, 'P')
        p.fill(rect(cx - 7, cy + 1, 14, 2), 'O')
        for x, y in ((cx - 10, cy - 8), (cx, cy - 11), (cx + 10, cy - 8)):
            p.set(x, y, 'P')
        # sparkles
        for x, y in ((cx - r * 0.55, cy - r * 0.65), (20, 14), (96, 16)):
            p.set(x, y, 'B'); p.set(x - 1, y, 'N'); p.set(x + 1, y, 'N'); p.set(x, y - 1, 'N'); p.set(x, y + 1, 'N')
    else:
        p.fill(poly([(cx - 4, cy + 3), (cx - 4, cy - 3), (cx - 2, cy - 1), (cx, cy - 4), (cx + 2, cy - 1), (cx + 4, cy - 3), (cx + 4, cy + 3)]), 'P')
        p.set(cx - r * 0.5, cy - r * 0.6, 'B')


# ---- victory: three homes that grow
def house(p, x, y, bw, bh, roof='roof', wall='paper', door=True, chimney=False):
    big = p.big
    rh = bh * 0.8
    if chimney:
        p.obj(rect(x + bw * 0.68, y - rh * 0.9, max(2, bw * 0.14), rh * 0.8), 'stone')
    p.obj(rect(x, y, bw, bh), wall)
    p.obj(poly([(x - bw * 0.12, y + 0.5), (x + bw / 2, y - rh), (x + bw * 1.12, y + 0.5)]), roof)
    if door:
        dw = max(2, int(bw * 0.24))
        p.fill(rect(x + bw * 0.5 - dw / 2, y + bh - max(3, bh * 0.5), dw, max(3, bh * 0.5)), 'J')
    if big and bw > 14:
        p.fill(rect(x + bw * 0.15, y + bh * 0.25, 3, 3), 'O')


def estate(p):
    w, h = p.w, p.h
    sky(p, int(h * 0.6))
    hills(p, int(h * 0.6), bumps=((0.15, 0.3), (0.85, 0.25)))
    hill = ellipse(w * 0.5, h * 1.05, w * 0.62, h * 0.42)
    p.obj(hill, 'leaf')
    if p.big:
        p.hatch(hill, 'F', step=4, where=lambda x, y: y > h * 0.8)
    bw, bh = w * 0.26, h * 0.26
    house(p, w * 0.37, h * 0.5, bw, bh, roof='straw', chimney=True)
    # a fence
    fy = h * 0.82
    for x in range(int(w * 0.12), int(w * 0.32), 3 if not p.big else 5):
        p.fill(rect(x, fy - (3 if not p.big else 6), 1 if not p.big else 2, 3 if not p.big else 6), 'J')
    p.fill(rect(w * 0.12, fy - (2 if not p.big else 4), w * 0.2, 1), 'J')
    if p.big:
        p.fill(rect(w * 0.12, fy - 2, w * 0.2, 1), 'J')
        # smoke
        for i, (x, y) in enumerate(((0.62, 0.14), (0.66, 0.08), (0.71, 0.04))):
            p.obj(disc(w * x, h * y + 2, 2 + i * 0.6), ('B', 'K', 'K'), outline=False)
        # a tree
        p.obj(rect(w * 0.8, h * 0.52, 3, h * 0.2), 'wood')
        p.obj(disc(w * 0.81, h * 0.42, 9), 'leaf')


def duchy(p):
    w, h = p.w, p.h
    sky(p, int(h * 0.62))
    hills(p, int(h * 0.62))
    p.obj(rect(-1, h * 0.8, w + 2, h * 0.3), 'leaf')
    big = p.big
    # a manor: a hall between two towers, a red roof, a gate
    hx, hy, hw, hh = w * 0.3, h * 0.42, w * 0.4, h * 0.38
    for tx in (w * 0.2, w * 0.7):
        tw = w * 0.1 if big else 5
        p.obj(rect(tx, h * 0.28, tw, h * 0.52), 'stone')
        p.obj(poly([(tx - 1.5, h * 0.29), (tx + tw / 2, h * (0.08 if big else 0.06)), (tx + tw + 1, h * 0.29)]), 'roof')
        if big:
            p.fill(rect(tx + tw / 2 - 1, h * 0.42, 3, 5), 'X')
    p.obj(rect(hx, hy, hw, hh), 'stone')
    p.obj(poly([(hx - 1, hy + 0.5), (hx + hw * 0.5, hy - h * 0.16), (hx + hw + 1, hy + 0.5)]), 'roof')
    gw = hw * 0.22
    gate = rect(hx + hw / 2 - gw / 2, hy + hh * 0.45, gw, hh * 0.55) + ellipse(hx + hw / 2, hy + hh * 0.45, gw / 2, gw / 2.4)
    p.fill(gate, 'X')
    if big:
        for i in range(3):
            p.fill(rect(hx + 6 + i * 12, hy + 6, 4, 6), 'O' if i != 1 else 'X')
        p.hatch(rect(hx + 1, hy + hh * 0.6, hw - 2, hh * 0.4 - 1), 'L', step=4)
        # a pennant on the right tower
        p.line((w * 0.75, h * 0.08), (w * 0.75, h * 0.0), 'A')
        p.fill(poly([(w * 0.76, 0), (w * 0.86, 2), (w * 0.76, 4)]), 'S')


def province(p):
    w, h = p.w, p.h
    big = p.big
    sky(p, int(h * 0.55))
    if big:
        for x, y in ((10, 8), (14, 6), (18, 8), (80, 12), (84, 10), (88, 12)):
            p.set(x, y, 'K')
    hills(p, int(h * 0.55), bumps=((0.1, 0.25), (0.9, 0.25)))
    hill = ellipse(w * 0.5, h * 1.2, w * 0.7, h * 0.5)
    p.obj(hill, 'leaf')
    # the castle: curtain wall, two towers, the great keep with a banner
    wy = h * 0.5
    p.obj(rect(w * 0.18, wy, w * 0.64, h * 0.3), 'stone')
    step = 3 if not big else 6
    for x in range(int(w * 0.18), int(w * 0.82), step * 2):
        p.obj(rect(x, wy - (2 if not big else 4), step, (2 if not big else 4) + 1), 'stone')
    for tx in (w * 0.12, w * 0.76):
        tw = w * 0.12
        p.obj(rect(tx, h * 0.3, tw, h * 0.5), 'stone')
        for x in range(int(tx), int(tx + tw), 3 if not big else 5):
            p.obj(rect(x, h * 0.3 - (2 if not big else 3), 2 if not big else 3, 3 if not big else 4), 'stone')
    kx, kw = w * 0.4, w * 0.2
    p.obj(rect(kx, h * 0.16, kw, h * 0.64), 'stone')
    p.obj(poly([(kx - 1, h * 0.17), (kx + kw / 2, h * (0.0 if big else 0.02)), (kx + kw + 0.5, h * 0.17)]), 'roof')
    gate = rect(kx + kw * 0.3, h * 0.6, kw * 0.4, h * 0.2) + ellipse(kx + kw / 2, h * 0.6, kw * 0.2, kw * 0.18)
    p.fill(gate, 'X')
    if big:
        p.fill(rect(kx + kw / 2 - 1, h * 0.3, 3, 6), 'O')
        p.hatch(rect(w * 0.18, wy + 8, w * 0.64, h * 0.3 - 9), 'L', step=4, where=lambda x, y: not (kx <= x < kx + kw))
        # banners on the towers
        for tx in (w * 0.12 + 6, w * 0.76 + 6):
            p.line((tx, h * 0.3 - 4), (tx, h * 0.3 - 14), 'A')
            p.fill(poly([(tx + 1, h * 0.3 - 14), (tx + 9, h * 0.3 - 11), (tx + 1, h * 0.3 - 8)]), 'O')
    else:
        p.set(kx + kw / 2, h * 0.36, 'O')


def curse(p):
    w, h = p.w, p.h
    big = p.big
    p.band(0, h, 'M')
    for y in range(h):
        for x in range(w):
            if (x + y) % 2 == 0 and y < h * 0.5:
                p.set(x, y, 'X')
    p.obj(rect(-1, h * 0.78, w + 2, h * 0.3), ('L', 'M', 'X'))
    # rain
    for i in range(0, w, 5 if not big else 6):
        for k in range(3 if not big else 5):
            y = h * 0.45 + ((i * 7 + k * 11) % int(h * 0.35))
            p.set(i + (k % 2), y, 'U')
            if big:
                p.set(i + (k % 2), y + 1, 'U')
    # a sad sprout in a pot
    cx = w * 0.5
    pot = poly([(cx - w * 0.09, h * 0.7), (cx + w * 0.09, h * 0.7), (cx + w * 0.07, h * 0.92), (cx - w * 0.07, h * 0.92)])
    p.obj(pot, 'copper')
    p.line((cx, h * 0.7), (cx + (1 if not big else 2), h * 0.55), 'G', 1 if not big else 2)
    p.obj(ellipse(cx + (3 if not big else 7), h * 0.6, (2.5 if not big else 6), (1.2 if not big else 2.5)), 'leaf')
    p.obj(ellipse(cx - (2 if not big else 5), h * 0.64, (2 if not big else 5), (1.2 if not big else 2.2)), 'leaf')
    # the cloud with a scowl
    cl = union(ellipse(cx - w * 0.14, h * 0.28, w * 0.13, h * 0.13), ellipse(cx + w * 0.02, h * 0.2, w * 0.17, h * 0.17),
               ellipse(cx + w * 0.17, h * 0.3, w * 0.12, h * 0.12), rect(cx - w * 0.22, h * 0.3, w * 0.44, h * 0.1))
    p.obj(cl, 'cloud')
    if big:
        for ex in (cx - 8, cx + 8):
            p.fill(rect(ex - 2, h * 0.26, 4, 2), 'A')
        p.line((cx - 12, h * 0.21), (cx - 5, h * 0.24), 'A')
        p.line((cx + 12, h * 0.21), (cx + 5, h * 0.24), 'A')
        p.fill(rect(cx - 3, h * 0.33, 6, 1), 'A')
        # a lightning bolt
        bolt = poly([(cx + 18, h * 0.38), (cx + 24, h * 0.38), (cx + 20, h * 0.48), (cx + 25, h * 0.48), (cx + 15, h * 0.66), (cx + 18, h * 0.52), (cx + 14, h * 0.52)])
        p.obj(bolt, ('N', 'N', 'O'))
    else:
        p.set(cx - 3, h * 0.27, 'A'); p.set(cx + 3, h * 0.27, 'A')
        p.set(cx - 4, h * 0.22, 'A'); p.set(cx + 4, h * 0.22, 'A')
        bolt = poly([(cx + 8, h * 0.38), (cx + 11, h * 0.38), (cx + 9, h * 0.5), (cx + 12, h * 0.5), (cx + 7, h * 0.66), (cx + 8, h * 0.54), (cx + 6, h * 0.54)])
        p.obj(bolt, ('N', 'N', 'O'))


# ---- kingdom
def barrel(p, cx, cy, rw, rh, mat='wood'):
    m = ellipse(cx, cy, rw, rh)
    p.obj(m, mat)
    k = 1 if not p.big else 2
    for dy in (-rh * 0.45, rh * 0.45):
        for x, y in m:
            if int(y) == int(cy + dy):
                p.set(x, y, 'M')
    if p.big:
        p.hatch(m, 'J', step=4, slope=0, where=lambda x, y: x > cx + rw * 0.3)


def cellar(p):
    w, h = p.w, p.h
    big = p.big
    interior(p)
    # a stone arch at the back with steps going up into light
    arch = rect(w * 0.06, h * 0.2, w * 0.3, h * 0.8) + ellipse(w * 0.21, h * 0.2, w * 0.15, h * 0.16)
    p.obj(arch, ('C', 'C', 'D'))
    n = 4 if not big else 6
    sw, sh = w * 0.34 / n, h * 0.5 / n
    for i in range(n):
        p.obj(rect(w * 0.04, h * 0.42 + i * sh, (i + 1) * sw, sh + 1), 'stone')
    # the floor and the barrels
    p.obj(rect(-1, h * 0.86, w + 2, h * 0.2), ('M', 'M', 'X'), outline=False)
    barrel(p, w * 0.56, h * 0.66, w * 0.12, h * 0.24)
    barrel(p, w * 0.82, h * 0.66, w * 0.12, h * 0.24)
    barrel(p, w * 0.69, h * 0.3, w * 0.11, h * 0.2)
    if big:
        # a candle
        p.obj(rect(w * 0.4, h * 0.62, 3, 8), 'paper')
        p.set(w * 0.4 + 1, h * 0.62 - 2, 'O'); p.set(w * 0.4 + 1, h * 0.62 - 3, 'N')
        # a mouse
        p.obj(ellipse(w * 0.95, h * 0.84, 4, 2.5), 'stone')
        p.set(w * 0.95 - 3, h * 0.84 - 1, 'A')


def moat(p):
    w, h = p.w, p.h
    big = p.big
    sky(p, int(h * 0.45))
    # a tower behind
    tx, tw = w * 0.56, w * 0.3
    p.obj(rect(tx, h * 0.04, tw, h * 0.6), 'stone')
    for x in range(int(tx), int(tx + tw), 3 if not big else 6):
        p.obj(rect(x, h * 0.0, 2 if not big else 3, h * 0.06), 'stone')
    if big:
        p.fill(rect(tx + tw / 2 - 2, h * 0.18, 4, 8), 'X')
        p.hatch(rect(tx + 1, h * 0.35, tw - 2, h * 0.25), 'L', step=4)
    # the bank and the water
    p.obj(rect(-1, h * 0.52, w + 2, h * 0.14), 'leaf')
    wat = rect(-1, h * 0.62, w + 2, h * 0.4)
    p.obj(wat, 'water', outline=False)
    for y in range(int(h * 0.68), h, 3 if not big else 4):
        for x in range(w):
            if (x + y * 3) % (9 if not big else 13) < (3 if not big else 4):
                p.set(x, y, 'U')
    # a duck, the reaction: it is on guard
    dx, dy = w * 0.26, h * 0.68
    body = ellipse(dx, dy, w * 0.12, h * 0.1)
    p.obj(body, 'paper')
    head = disc(dx + w * 0.08, dy - h * 0.16, h * 0.08)
    p.obj(head, 'paper')
    bill = poly([(dx + w * 0.11, dy - h * 0.15), (dx + w * 0.17, dy - h * 0.13), (dx + w * 0.11, dy - h * 0.11)])
    p.obj(bill, 'gold', outline=False)
    p.set(dx + w * 0.085, dy - h * 0.18, 'A')
    if big:
        # a tiny helmet
        p.obj(ellipse(dx + w * 0.075, dy - h * 0.22, 5, 3) , 'iron')
        p.fill(rect(dx - 8, dy - 2, 8, 1), 'K')


def village(p):
    w, h = p.w, p.h
    big = p.big
    sky(p, int(h * 0.55))
    hills(p, int(h * 0.55))
    p.obj(rect(-1, h * 0.78, w + 2, h * 0.3), 'leaf')
    house(p, w * 0.06, h * 0.48, w * 0.2, h * 0.32, roof='roof')
    house(p, w * 0.72, h * 0.5, w * 0.2, h * 0.3, roof='straw')
    house(p, w * 0.32, h * 0.38, w * 0.22, h * 0.42, roof='roof', chimney=True)
    # the well in front
    wx, wy = w * 0.62, h * 0.74
    p.obj(rect(wx - w * 0.07, wy - h * 0.34, max(1, w * 0.015), h * 0.34), 'wood')
    p.obj(rect(wx + w * 0.055, wy - h * 0.34, max(1, w * 0.015), h * 0.34), 'wood')
    p.obj(poly([(wx - w * 0.1, wy - h * 0.32), (wx, wy - h * 0.46), (wx + w * 0.1, wy - h * 0.32)]), 'straw')
    p.obj(ellipse(wx, wy, w * 0.08, h * 0.12), 'stone')
    p.fill(ellipse(wx, wy - h * 0.06, w * 0.06, h * 0.04), 'X')
    if big:
        p.line((wx, wy - h * 0.3), (wx, wy - h * 0.12), 'A')
        p.obj(rect(wx - 2, wy - h * 0.14, 4, 4), 'wood')
        p.hatch(rect(0, h * 0.84, w, h * 0.16), 'F', step=4)


def woodcutter(p):
    w, h = p.w, p.h
    big = p.big
    sky(p, int(h * 0.5))
    # pines behind
    for fx, s in ((0.1, 1.0), (0.24, 0.8), (0.82, 1.1), (0.95, 0.8)):
        cx = w * fx
        top = h * (0.5 - 0.42 * s)
        p.obj(poly([(cx, top), (cx + w * 0.08 * s, h * 0.62), (cx - w * 0.08 * s, h * 0.62)]), ('F', 'G', 'G'), outline=big)
    p.obj(rect(-1, h * 0.7, w + 2, h * 0.32), 'leaf')
    # a stump with an axe in it
    sx, sy = w * 0.5, h * 0.66
    stump = rect(sx - w * 0.14, sy, w * 0.28, h * 0.22)
    p.obj(stump, 'wood')
    top = ellipse(sx, sy, w * 0.14, h * 0.08)
    p.obj(top, ('N', 'H', 'H'))
    if big:
        for r in (4, 8, 12):
            for x, y in ellipse(sx, sy, r * 0.9, r * 0.36):
                pass
        p.fill([q for q in ellipse(sx, sy, 8, 3) if q not in ellipse(sx, sy, 6.5, 2)], 'I')
        p.hatch(stump, 'J', step=4, slope=0, where=lambda x, y: y > sy + 4)
    # the axe: handle up and right, the head buried in the top
    hb = (sx + w * 0.02, sy - h * 0.02)
    he = (sx + w * 0.24, sy - h * 0.5)
    p.obj(capsule(hb, he, 1.0 if not big else 2.0), 'wood')
    head = poly([(sx - w * 0.09, sy + h * 0.02), (sx - w * 0.05, sy - h * 0.18), (sx + w * 0.06, sy - h * 0.1), (sx + w * 0.04, sy + h * 0.02)])
    p.obj(head, 'silver')
    # logs
    for i, lx in enumerate((w * 0.12, w * 0.2, w * 0.16)):
        ly = h * (0.86 if i < 2 else 0.76)
        p.obj(ellipse(lx, ly, w * 0.045, h * 0.08), ('H', 'I', 'J'))
        p.set(lx, ly, 'J')


def workshop(p):
    w, h = p.w, p.h
    big = p.big
    interior(p)
    # a window with daylight
    p.obj(rect(w * 0.6, h * 0.08, w * 0.3, h * 0.34), ('C', 'C', 'D'))
    p.fill(rect(w * 0.75, h * 0.08, 1 if not big else 2, h * 0.34), 'J')
    p.fill(rect(w * 0.6, h * 0.25, w * 0.3, 1 if not big else 2), 'J')
    # tools on the wall
    p.obj(capsule((w * 0.12, h * 0.12), (w * 0.12, h * 0.42), 1 if not big else 1.6), 'wood')
    p.obj(rect(w * 0.12 - (3 if not big else 6), h * 0.1, 6 if not big else 13, 3 if not big else 6), 'iron')
    if big:
        # a saw
        p.obj(poly([(w * 0.24, h * 0.12), (w * 0.44, h * 0.18), (w * 0.44, h * 0.28), (w * 0.24, h * 0.24)]), 'silver')
        p.obj(rect(w * 0.2, h * 0.11, 6, 13), 'wood')
        for x in range(int(w * 0.25), int(w * 0.44), 3):
            p.set(x, h * 0.24 + (x - w * 0.24) * 0.04 + 1, 'A')
    # the bench
    p.obj(rect(w * 0.04, h * 0.56, w * 0.92, h * 0.1), 'wood')
    p.obj(rect(w * 0.1, h * 0.66, w * 0.05, h * 0.4), 'darkwood')
    p.obj(rect(w * 0.85, h * 0.66, w * 0.05, h * 0.4), 'darkwood')
    # on the bench: a chair being made and a mallet
    p.obj(rect(w * 0.48, h * 0.24, w * 0.04, h * 0.32), 'wood')
    p.obj(rect(w * 0.48, h * 0.38, w * 0.2, h * 0.05), 'wood')
    p.obj(rect(w * 0.64, h * 0.38, w * 0.04, h * 0.18), 'wood')
    p.obj(capsule((w * 0.22, h * 0.5), (w * 0.36, h * 0.44), 1 if not big else 1.5), 'wood')
    p.obj(rect(w * 0.18, h * 0.38, w * 0.08, h * 0.16), 'wood')
    if big:
        p.fill(rect(w * 0.06, h * 0.55, w * 0.88, 1), 'H')
        for x in range(int(w * 0.4), int(w * 0.46)):
            p.set(x, h * 0.54, 'N')


def smithy(p):
    w, h = p.w, p.h
    big = p.big
    interior(p)
    # the forge on the left: a stone hearth under a hood, the fire in its mouth
    p.obj(poly([(-1, h * 0.04), (w * 0.3, h * 0.04), (w * 0.24, h * 0.3), (-1, h * 0.3)]), 'stone')
    p.obj(rect(-1, h * 0.42, w * 0.3, h * 0.46), 'stone')
    mouth = rect(w * 0.03, h * 0.5, w * 0.2, h * 0.26)
    p.obj(mouth, ('X', 'X', 'X'), light=False, shade=False)
    fl = [(0.05, 0.6), (0.1, 0.42), (0.15, 0.55), (0.19, 0.4), (0.22, 0.7)]
    pts = [(w * 0.04, h * 0.76)] + [(w * a, h * (b + 0.08)) for a, b in fl] + [(w * 0.22, h * 0.76)]
    p.obj(poly(pts), ('N', 'O', 'S'), outline=False)
    p.obj(rect(w * 0.06, h * 0.68, w * 0.14, h * 0.08), ('N', 'N', 'O'), outline=False)
    if big:
        p.hatch(rect(0, h * 0.06, w * 0.24, h * 0.22), 'L', step=4)
        for y in range(int(h * 0.44), int(h * 0.86), 6):
            p.fill(rect(0, y, w * 0.3, 1), 'M')
    p.obj(rect(-1, h * 0.86, w + 2, h * 0.2), ('M', 'M', 'X'), outline=False)
    # the anvil
    ax, ay = w * 0.56, h * 0.52
    top = poly([(ax - w * 0.3, ay), (ax + w * 0.22, ay), (ax + w * 0.22, ay + h * 0.1), (ax - w * 0.12, ay + h * 0.12)])
    p.obj(top, 'iron')
    p.obj(rect(ax - w * 0.06, ay + h * 0.1, w * 0.18, h * 0.16), 'iron')
    p.obj(rect(ax - w * 0.14, ay + h * 0.24, w * 0.34, h * 0.1), 'iron')
    # a red hot bar on it, and the hammer coming down
    p.obj(rect(ax - w * 0.08, ay - (2 if not big else 4), w * 0.2, 2 if not big else 4), ('N', 'O', 'S'))
    hx, hy = ax + w * 0.12, ay - h * 0.32
    p.obj(capsule((hx, hy), (hx + w * 0.22, hy - h * 0.12), 1 if not big else 2), 'wood')
    p.obj(rect(hx - w * 0.05, hy - h * 0.12, w * 0.08, h * 0.2), 'iron')
    # sparks
    sp = [(-0.14, -0.1), (-0.2, -0.2), (-0.08, -0.24), (0.0, -0.18), (-0.26, -0.06)]
    for i, (dx, dy) in enumerate(sp if big else sp[:3]):
        x, y = ax + dx * w, ay + dy * h
        p.set(x, y, 'N')
        if big:
            p.set(x + 1, y, 'O'); p.set(x, y + 1, 'O'); p.set(x - 1, y, 'O') if i % 2 else None


def militia(p):
    w, h = p.w, p.h
    big = p.big
    sky(p, int(h * 0.62))
    hills(p, int(h * 0.62))
    p.obj(rect(-1, h * 0.84, w + 2, h * 0.2), 'leaf')
    # two crossed pitchforks behind a round shield with a bold stripe
    for a, b in (((w * 0.2, h * 0.98), (w * 0.72, h * 0.06)), ((w * 0.8, h * 0.98), (w * 0.28, h * 0.06))):
        p.obj(capsule(a, b, 1 if not big else 1.6), 'wood')
        tx, ty = b
        d = 1 if b[0] > a[0] else -1
        ux, uy = (b[0] - a[0]), (b[1] - a[1])
        ll = (ux * ux + uy * uy) ** 0.5
        ux, uy = ux / ll, uy / ll
        nx, ny = -uy, ux
        L = 4 if not big else 9
        sp = 1.6 if not big else 3.5
        cross = [(tx + nx * sp * k, ty + ny * sp * k) for k in (-1, 1)]
        p.obj(capsule(cross[0], cross[1], 0.5 if not big else 0.9), 'silver', outline=big)
        for k in (-1, 0, 1):
            st = (tx + nx * sp * k, ty + ny * sp * k)
            p.obj(capsule(st, (st[0] + ux * L, st[1] + uy * L), 0.5 if not big else 0.9), 'silver', outline=big)
    cx, cy, r = w * 0.5, h * 0.56, h * 0.34
    p.obj(disc(cx, cy, r), 'wood')
    p.obj(disc(cx, cy, r - (2 if not big else 4)), ('S', 'S', 'T'), outline=False)
    p.fill(rect(cx - (1 if not big else 3), cy - r + 2, 3 if not big else 6, 2 * r - 3), 'B')
    p.obj(disc(cx, cy, 2 if not big else 5), 'silver')
    if big:
        for ang in range(0, 360, 45):
            import math
            x = cx + (r - 2) * math.cos(math.radians(ang))
            y = cy + (r - 2) * math.sin(math.radians(ang))
            p.set(x, y, 'K')


def remodel(p):
    w, h = p.w, p.h
    big = p.big
    sky(p, int(h * 0.75))
    p.obj(rect(-1, h * 0.84, w + 2, h * 0.2), 'leaf')
    # a wall half built of stone blocks, with a ladder and a crane rope lifting one block
    bw, bh = (6, 4) if not big else (12, 8)
    heights = [5, 5, 4, 3, 2, 1] if not big else [6, 6, 5, 4, 3, 2, 1]
    x0 = w * 0.06
    for i, n in enumerate(heights):
        for k in range(n):
            off = (bw // 2) if k % 2 else 0
            x = x0 + i * bw + off
            y = h * 0.84 - (k + 1) * bh
            p.obj(rect(x, y, bw - 1, bh - 1), 'stone')
    # the ladder
    lx = w * 0.56
    p.obj(capsule((lx, h * 0.86), (lx + w * 0.08, h * 0.16), 0.6 if not big else 1), 'wood', outline=big)
    p.obj(capsule((lx + w * 0.08, h * 0.86), (lx + w * 0.16, h * 0.16), 0.6 if not big else 1), 'wood', outline=big)
    for k in range(1, 6 if not big else 9):
        t = k / (6 if not big else 9)
        y = h * 0.86 - t * h * 0.7
        p.line((lx + t * w * 0.08, y), (lx + w * 0.08 + t * w * 0.08, y), 'J')
    # the crane
    p.obj(rect(w * 0.84, h * 0.06, 2 if not big else 4, h * 0.78), 'wood')
    p.obj(rect(w * 0.6, h * 0.06, w * 0.28, 2 if not big else 3), 'wood')
    rx = w * 0.7
    p.line((rx, h * 0.08), (rx, h * 0.34), 'A')
    p.obj(rect(rx - bw / 2, h * 0.34, bw, bh), ('O', 'H', 'I'))
    if big:
        p.line((w * 0.86, h * 0.12), (w * 0.66, h * 0.08), 'J')


def market(p):
    w, h = p.w, p.h
    big = p.big
    sky(p, int(h * 0.7))
    p.obj(rect(-1, h * 0.82, w + 2, h * 0.2), 'stone')
    # the stall: a striped awning, the counter with fruit
    ax0, ax1 = w * 0.08, w * 0.92
    ay = h * 0.1
    aw = rect(ax0, ay, ax1 - ax0, h * 0.2)
    p.obj(aw, 'paper')
    stripe = (ax1 - ax0) / (5 if not big else 7)
    for x, y in aw:
        if int((x - ax0) // stripe) % 2 == 0:
            p.set(x, y, 'S' if y > ay else 'Q')
    # scalloped edge
    for i in range(5 if not big else 7):
        cx = ax0 + (i + 0.5) * stripe
        p.obj(ellipse(cx, h * 0.3, stripe / 2, h * 0.06), ('S', 'S', 'T') if i % 2 == 0 else 'paper')
    p.obj(rect(w * 0.12, h * 0.34, 2 if not big else 3, h * 0.5), 'wood')
    p.obj(rect(w * 0.86, h * 0.34, 2 if not big else 3, h * 0.5), 'wood')
    p.obj(rect(w * 0.06, h * 0.62, w * 0.88, h * 0.22), 'wood')
    if big:
        p.hatch(rect(w * 0.06 + 1, h * 0.66, w * 0.88 - 2, h * 0.16), 'J', step=4, slope=0)
    # fruit and a fish
    fr = 2 if not big else 4.5
    for i, (fx, mat) in enumerate(((0.2, 'red'), (0.28, 'gold'), (0.36, 'red'), (0.24, 'leaf'), (0.32, 'red'))):
        y = h * 0.58 if i < 3 else h * 0.48
        p.obj(disc(w * fx, y, fr), mat)
    p.obj(ellipse(w * 0.6, h * 0.55, w * 0.1, h * 0.06), 'silver')
    p.obj(poly([(w * 0.69, h * 0.55), (w * 0.75, h * 0.48), (w * 0.75, h * 0.62)]), 'silver')
    p.set(w * 0.53, h * 0.54, 'A')
    # a coin sign
    p.obj(disc(w * 0.82, h * 0.48, 2.5 if not big else 6), 'gold')


def council_room(p):
    w, h = p.w, p.h
    big = p.big
    interior(p)
    # two tall arched windows
    for fx in (0.22, 0.78):
        x = w * fx
        win = rect(x - w * 0.07, h * 0.16, w * 0.14, h * 0.34) + ellipse(x, h * 0.16, w * 0.07, h * 0.1)
        p.obj(win, ('C', 'C', 'D'))
        p.fill(rect(x, h * 0.06, 1, h * 0.44), 'J')
    # a red banner in the middle
    p.obj(poly([(w * 0.42, h * 0.02), (w * 0.58, h * 0.02), (w * 0.58, h * 0.38), (w * 0.5, h * 0.32), (w * 0.42, h * 0.38)]), 'red')
    p.obj(disc(w * 0.5, h * 0.16, 1.5 if not big else 4), 'gold')
    # the round table, seen from the side, with chairs and candles
    p.obj(ellipse(w * 0.5, h * 0.66, w * 0.4, h * 0.13), 'wood')
    for fx in (0.2, 0.4, 0.6, 0.8):
        p.obj(rect(w * fx - (1.5 if not big else 3), h * 0.42, 3 if not big else 6, h * 0.22), 'darkwood')
    p.obj(ellipse(w * 0.5, h * 0.64, w * 0.4, h * 0.11), ('H', 'H', 'I'), outline=False)
    p.obj(rect(w * 0.46, h * 0.74, w * 0.08, h * 0.3), 'darkwood')
    for fx in (0.36, 0.64):
        p.obj(rect(w * fx, h * 0.52, 1 if not big else 3, h * 0.1), 'paper', outline=big)
        p.set(w * fx + (0 if not big else 1), h * 0.5, 'O')
        if big:
            p.set(w * fx + 1, h * 0.48, 'N')
    if big:
        # papers on the table
        p.obj(rect(w * 0.44, h * 0.6, 8, 4), 'paper')


CARDS = [
    # kind, title, types, cost, picture, the zoom text (5 x 7 capitals, our placeholder wording for layout only)
    ('Copper', 'COPPER', ['Treasure'], 0, copper),
    ('Silver', 'SILVER', ['Treasure'], 3, silver),
    ('Gold', 'GOLD', ['Treasure'], 6, gold),
    ('Estate', 'ESTATE', ['Victory'], 2, estate),
    ('Duchy', 'DUCHY', ['Victory'], 5, duchy),
    ('Province', 'PROVINCE', ['Victory'], 8, province),
    ('Curse', 'CURSE', ['Curse'], 0, curse),
    ('Cellar', 'CELLAR', ['Action'], 2, cellar),
    ('Moat', 'MOAT', ['Action', 'Reaction'], 2, moat),
    ('Village', 'VILLAGE', ['Action'], 3, village),
    ('Woodcutter', 'WOODCUTTER', ['Action'], 3, woodcutter),
    ('Workshop', 'WORKSHOP', ['Action'], 3, workshop),
    ('Smithy', 'SMITHY', ['Action'], 4, smithy),
    ('Militia', 'MILITIA', ['Action', 'Attack'], 4, militia),
    ('Remodel', 'REMODEL', ['Action'], 4, remodel),
    ('Market', 'MARKET', ['Action'], 5, market),
    ('CouncilRoom', 'COUNCIL ROOM', ['Action'], 5, council_room),
]

from pictures_later import later
CARDS += later((sky, hills, interior))

# Rising Sun: kept apart from CARDS so the classic game's lists, sheets and order do not change
from pictures_rising_sun import rising, DEBT
RS_KINGDOM, RS_EVENTS, RS_PROPHECIES = rising((sky, hills, interior))
RISING = RS_KINGDOM + RS_EVENTS + RS_PROPHECIES


def draw(kind, size):
    for k, t, ty, c, f in CARDS + RISING:
        if k == kind:
            p = Pic(*size)
            f(p)
            return p.rows()
    raise KeyError(kind)
