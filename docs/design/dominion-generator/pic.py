"""The picture painter: woodcut style pictures as letter grids on the shared picture palette.

Each object is a mask; it is painted with its material's three tones (light where the light from the top left
catches it, shade on its bottom and right edges) and an ink keyline round its outside. Objects are painted
back to front, so a later object's keyline cuts into an earlier one. It only runs inside the generator: the
design file holds the finished grids."""
import math

# letter -> (name, hex): the 24 colour picture palette shared by every card picture
PICTURE = [
    ('A', 'Ink', '2A1A1C'), ('B', 'Paper', 'F4E8CB'), ('C', 'Sky', 'C9DDD8'), ('D', 'Far', '9EC0C2'),
    ('E', 'Leaf Light', 'B5C46A'), ('F', 'Leaf', '7C9A43'), ('G', 'Leaf Dark', '46612D'),
    ('H', 'Wood Light', 'DDA466'), ('I', 'Wood', 'B06E3E'), ('J', 'Wood Dark', '6E4028'),
    ('K', 'Stone Light', 'D6CFC0'), ('L', 'Stone', 'A39A8C'), ('M', 'Stone Dark', '6A625C'),
    ('N', 'Gold Light', 'FFE69A'), ('O', 'Gold', 'E8AE3E'), ('P', 'Gold Dark', 'A8692A'),
    ('Q', 'Copper Light', 'F0A27A'), ('R', 'Copper', 'C46A3E'), ('S', 'Red', 'D65A4C'), ('T', 'Red Dark', '8E3238'),
    ('U', 'Water Light', '8EC3D8'), ('V', 'Water', '4F86B2'), ('W', 'Water Dark', '2F527A'), ('X', 'Dusk', '3E2F38'),
]
PIC_HEX = {k: h for k, n, h in PICTURE}
PIC_NAME = {k: n for k, n, h in PICTURE}

MAT = {
    'leaf': 'EFG', 'wood': 'HIJ', 'stone': 'KLM', 'gold': 'NOP', 'copper': 'QRJ', 'red': 'QST',
    'water': 'UVW', 'silver': 'BKL', 'cloth': 'BKL', 'cloud': 'KLM', 'dusk': 'MMX', 'iron': 'LMX',
    'paper': 'BBK', 'roof': 'QST', 'straw': 'NOP', 'darkwood': 'IJX', 'sky': 'CCD', 'farleaf': 'DFG',
}


class Pic:
    def __init__(self, w, h, fill='C'):
        self.w, self.h = w, h
        self.g = [[fill] * w for _ in range(h)]
        self.big = w > 60

    # ---- low level
    def set(self, x, y, ch):
        x, y = int(x), int(y)
        if 0 <= x < self.w and 0 <= y < self.h:
            self.g[y][x] = ch

    def get(self, x, y):
        if 0 <= x < self.w and 0 <= y < self.h:
            return self.g[y][x]
        return None

    def rows(self):
        return [''.join(r) for r in self.g]

    # ---- backgrounds (no keyline)
    def band(self, y0, y1, ch, x0=0, x1=None):
        for y in range(max(0, y0), min(self.h, y1)):
            for x in range(x0, self.w if x1 is None else x1):
                self.set(x, y, ch)

    def dither_row(self, y, ch, phase=0, x0=0, x1=None):
        for x in range(x0, self.w if x1 is None else x1):
            if (x + phase) % 2 == 0:
                self.set(x, y, ch)

    def fill(self, mask, ch):
        for x, y in mask:
            self.set(x, y, ch)

    # ---- the woodcut object
    def obj(self, mask, mat, outline=True, light=True, shade=True, keep=None):
        """Paint mask with the material's tones, then an ink keyline round it (4 neighbours).
        keep: letters the keyline must not overwrite."""
        m = set((int(x), int(y)) for x, y in mask if 0 <= x < self.w and 0 <= y < self.h)
        lt, base, sh = MAT[mat] if isinstance(mat, str) and mat in MAT else mat
        for x, y in m:
            ch = base
            if shade and ((x + 1, y) not in m or (x, y + 1) not in m):
                ch = sh
            if light and ((x - 1, y) not in m or (x, y - 1) not in m):
                ch = lt
            self.set(x, y, ch)
        if outline:
            ring = set()
            for x, y in m:
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    q = (x + dx, y + dy)
                    if q not in m:
                        ring.add(q)
            for x, y in ring:
                if keep and self.get(x, y) in keep:
                    continue
                self.set(x, y, 'A')
        return m

    def hatch(self, mask, ch, step=3, slope=1, where=None):
        """Woodcut hatching: diagonal lines of ch inside the mask; where(x, y) limits it (for example the lower half)."""
        for x, y in mask:
            if (x + slope * y) % step == 0 and (where is None or where(x, y)):
                self.set(x, y, ch)

    def line(self, a, b, ch, width=1):
        (x0, y0), (x1, y1) = a, b
        n = int(max(abs(x1 - x0), abs(y1 - y0))) + 1
        for i in range(n + 1):
            t = i / max(1, n)
            x, y = x0 + (x1 - x0) * t, y0 + (y1 - y0) * t
            for k in range(width):
                self.set(round(x), round(y) + k, ch)

    def text(self, pts, ch):
        for x, y in pts:
            self.set(x, y, ch)


# ---- masks
def rect(x, y, w, h):
    return [(i, j) for j in range(int(y), int(y + h)) for i in range(int(x), int(x + w))]


def ellipse(cx, cy, rx, ry):
    out = []
    for j in range(int(cy - ry - 1), int(cy + ry + 2)):
        for i in range(int(cx - rx - 1), int(cx + rx + 2)):
            if ((i + 0.5 - cx) / rx) ** 2 + ((j + 0.5 - cy) / ry) ** 2 <= 1.0:
                out.append((i, j))
    return out


def disc(cx, cy, r):
    return ellipse(cx, cy, r, r)


def poly(pts):
    xs = [p[0] for p in pts]
    ys = [p[1] for p in pts]
    out = []
    n = len(pts)
    for j in range(int(min(ys)) - 1, int(max(ys)) + 2):
        for i in range(int(min(xs)) - 1, int(max(xs)) + 2):
            px, py = i + 0.5, j + 0.5
            inside = False
            k = n - 1
            for m in range(n):
                xi, yi = pts[m]
                xk, yk = pts[k]
                if (yi > py) != (yk > py) and px < (xk - xi) * (py - yi) / (yk - yi) + xi:
                    inside = not inside
                k = m
            if inside:
                out.append((i, j))
    return out


def capsule(a, b, r):
    ax, ay = a
    bx, by = b
    dx, dy = bx - ax, by - ay
    ll = dx * dx + dy * dy or 1
    out = []
    for j in range(int(min(ay, by) - r - 1), int(max(ay, by) + r + 2)):
        for i in range(int(min(ax, bx) - r - 1), int(max(ax, bx) + r + 2)):
            x, y = i + 0.5, j + 0.5
            t = max(0, min(1, ((x - ax) * dx + (y - ay) * dy) / ll))
            px, py = ax + t * dx, ay + t * dy
            if (x - px) ** 2 + (y - py) ** 2 <= r * r:
                out.append((i, j))
    return out


def union(*ms):
    s = []
    seen = set()
    for m in ms:
        for p in m:
            if p not in seen:
                seen.add(p)
                s.append(p)
    return s


def minus(m, n):
    n = set(n)
    return [p for p in m if p not in n]


def rot(p, c, deg):
    a = math.radians(deg)
    x, y = p[0] - c[0], p[1] - c[1]
    return (c[0] + x * math.cos(a) - y * math.sin(a), c[1] + x * math.sin(a) + y * math.cos(a))
