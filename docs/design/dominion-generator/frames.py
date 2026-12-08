"""The card frames in both sizes, the backs, the empty slot, and the geometry of a card.

A frame is a tone grid: 1 to 5 are the type row's tones, A is Ink, B Paper, C Paper Shade, D Paper Light.
'.' is left out: the picture window (the picture is drawn there) and the corners cut by the type's shape."""

# The geometry of the two sizes (x, y, w, h), all inclusive of nothing outside the card.
TABLE = {
    'w': 56, 'h': 80, 'border': 3,
    'title': (3, 3, 50, 10),     # paper plate; the 3 x 5 title is centred on row 6 (rows 6 to 10)
    'pic': (4, 14, 48, 28),      # the picture window, with an Ink line round it (rows 13 and 42, columns 3 and 52)
    'body': (3, 45, 50, 16),     # the price strip: cost coin on the left, the glance line on the right
    'band': (3, 63, 50, 10),     # the type band: icons and the type word
    'foot': (1, 73, 54, 6),      # the foot of the frame, carrying the type's pattern
    'coin': (5, 47),             # where the 13 x 13 cost coin goes
    'corner': 3,
}
ZOOM = {
    'w': 128, 'h': 176, 'border': 5,
    'title': (5, 5, 118, 18),    # the cost coin (16 x 16) at (7, 6); the title (3 x 5 at 2x) centred in x 26 to 120, row 9
    'pic': (8, 26, 112, 72),     # Ink line on rows 25 and 98, columns 7 and 120
    'body': (5, 101, 118, 56),   # the rules text: 6 lines of 5 x 7, pitch 9, first line on row 104
    'band': (5, 159, 118, 12),   # the type band: icons and the full type line
    'foot': (1, 172, 126, 3),
    'coin': (7, 6),
    'corner': 6,
}

# Rising Sun: the landscape cards (Events and Prophecies), table and zoom size. 'side' is the paper plate beside the picture
# (cost and glance, or the Sun count), 'strip' a paper plate under the zoom picture (the Sun tokens, or how an Event is bought).
LAND_TABLE = {
    'w': 108, 'h': 60, 'border': 3, 'zoom': False,
    'title': (3, 3, 102, 10),    # title 3 x 5, centred, row 6
    'pic': (4, 14, 48, 28),      # Ink line on rows 13 and 42, columns 3 and 52
    'body': (55, 14, 50, 28),    # the side plate: cost coin (or Debt) at (57, 16), glance in x 72 to 103
    'band': (3, 46, 102, 10),    # icon at row 47, word at row 49
    'foot': (1, 57, 106, 2),
    'coin': (57, 16),
    'corner': 3,
}
LAND_ZOOM = {
    'w': 256, 'h': 136, 'border': 5, 'zoom': True,
    'title': (5, 5, 246, 18),    # cost badge at (7, 6); title 3 x 5 at 2x centred in x 26 to 248, row 9
    'pic': (8, 26, 112, 72),     # Ink line on rows 25 and 98, columns 7 and 120
    'body': (123, 25, 128, 91),  # the rules: 9 lines of 5 x 7, 20 letters a line, first line row 28, pitch 9
    'strip': (8, 101, 112, 15),  # under the picture: the Sun tokens (Prophecy) or BUY ONCE A TURN (Event)
    'band': (5, 119, 246, 12),   # icons at row 121, type line at row 122
    'foot': (1, 132, 254, 3),
    'coin': (7, 6),
    'corner': 6,
}

# the colour of the type word on the band: Ink on the light bands, Paper with a tone 5 drop shadow on the dark ones
BAND_TEXT = {'Treasure': 'Ink', 'Victory': 'Paper', 'Action': 'Ink', 'Attack': 'Paper', 'Reaction': 'Ink', 'Curse': 'Ink',
             'Duration': 'Ink', 'Shadow': 'Paper', 'Omen': 'Ink', 'Command': 'Ink', 'Event': 'Ink', 'Prophecy': 'Paper'}

TYPES = ['Treasure', 'Victory', 'Action', 'Attack', 'Reaction', 'Curse']
SHAPE = {
    # corner style, band end style, foot pattern, the reason it reads without colour
    'Treasure': ('round', 'round', 'beads', 'round corners, a milled edge of beads in the foot, round band ends'),
    'Victory': ('chamfer', 'swallow', 'laurel', 'cut corners, a swallowtail notch at each band end, a row of laurel leaves in the foot'),
    'Action': ('square', 'flat', 'plain', 'square corners, flat band ends, a plain foot'),
    'Attack': ('square', 'saw', 'saw', 'square corners, a saw tooth foot, notched band ends'),
    'Reaction': ('round', 'point', 'wave', 'round corners, pointed band ends, a wave in the foot'),
    'Curse': ('bite', 'rag', 'crack', 'bitten corners, ragged band ends, a crack in the foot'),
    # Rising Sun
    'Duration': ('step', 'clip', 'hourglass', 'stepped corners, band ends clipped on a slant like a bookmark, a row of hourglasses in the foot'),
    'Shadow': ('notch', 'fade', 'cloud', 'square notched corners, band ends that fade out in a checker, a row of low clouds in the foot'),
    'Omen': ('round', 'bead', 'rays', 'round corners, a bead cut at each band end, short rays rising in the foot'),
    'Command': ('square', 'step', 'chevron', 'square corners, stepped band ends, a row of chevrons in the foot'),
    'Event': ('notch', 'flat', 'ticket', 'a landscape card: notched corners, flat band ends, a perforated foot like a ticket'),
    'Prophecy': ('round', 'bead', 'stars', 'a landscape card: round corners, bead band ends, a row of stars in the foot'),
}
RS_TYPES = ['Duration', 'Shadow', 'Omen', 'Command', 'Event', 'Prophecy']


def frame_type(types):
    """The frame colour and shape of a card: the most specific type wins (Attack and Reaction over Action). Rising Sun adds:
    Duration first (it stays on the table, so the frame must say so), then Attack, Reaction, Shadow, Omen, Command."""
    for t in ('Event', 'Prophecy', 'Duration', 'Attack', 'Reaction', 'Shadow', 'Omen', 'Command', 'Curse', 'Victory', 'Treasure', 'Action'):
        if t in types:
            return t
    return 'Action'


def _blank(w, h, ch='.'):
    return [[ch] * w for _ in range(h)]


def _corner_cut(style, r, i, j):
    """True if pixel (i, j) measured from the corner (0, 0 is the very corner) is cut away."""
    if style == 'square':
        return False
    if style == 'round':
        if i >= r or j >= r:
            return False
        return (r - i - 0.5) ** 2 + (r - j - 0.5) ** 2 > r * r
    if style == 'chamfer':
        return i + j < r
    if style == 'bite':
        bite = [3, 2, 2, 1, 1, 0] if r <= 3 else [6, 5, 5, 3, 3, 2, 2, 1, 0, 0]
        bite2 = [2, 1, 1, 0] if r <= 3 else [4, 4, 3, 2, 1, 1, 0]
        return (j < len(bite) and i < bite[j]) or (i < len(bite2) and j < bite2[i])
    if style == 'step':
        if r <= 3:
            return (i < 1 and j < 3) or (j < 1 and i < 3)
        return (i < 2 and j < 6) or (j < 2 and i < 6) or (i < 4 and j < 4)
    if style == 'notch':
        return i < r - 1 and j < r - 1
    return False


def _rect(g, x, y, w, h, ch):
    for j in range(y, y + h):
        for i in range(x, x + w):
            g[j][i] = ch


def _plate(g, x, y, w, h):
    """A paper plate: Paper with a Paper Light top and left, Paper Shade bottom and right, and a tone 5 cut line round it."""
    _rect(g, x, y, w, h, 'B')
    for i in range(x, x + w):
        g[y][i] = 'D'
        g[y + h - 1][i] = 'C'
    for j in range(y, y + h):
        g[j][x] = 'D'
        g[j][x + w - 1] = 'C'
    g[y][x + w - 1] = 'B'
    g[y + h - 1][x] = 'B'


def _band(g, x, y, w, h, end, zoom):
    """The type band: tone 3 with a tone 2 top row and a tone 4 bottom row, ends shaped by the type; Ink line above and below."""
    for i in range(x - 1, x + w + 1):
        g[y - 1][i] = 'A'
        g[y + h][i] = 'A'
    _rect(g, x, y, w, h, '3')
    for i in range(x, x + w):
        g[y][i] = '2'
        g[y + 1][i] = '2' if zoom else g[y + 1][i]
        g[y + h - 1][i] = '4'
    for j in range(y, y + h):
        g[j][x] = '2'
        g[j][x + w - 1] = '4'
    # shaped ends: what is cut becomes the frame's tone 5 (a dark notch), so the shape shows on any colour
    d = 3 if not zoom else 5
    mid = h / 2.0
    for j in range(y, y + h):
        t = j - y + 0.5
        for k in range(d):
            cut = False
            if end == 'round':
                cut = (d - k - 0.5) ** 2 / d ** 2 + (t - mid) ** 2 / mid ** 2 > 1.0
            elif end == 'swallow':
                cut = abs(t - mid) < (d - k) * 0.6
            elif end == 'saw':
                per = 4 if not zoom else 6
                cut = (int(t) % per) < (per / 2) and k < d - 1
            elif end == 'point':
                cut = abs(t - mid) > (k + 1) * (mid / d)
            elif end == 'rag':
                cut = ((j * 7 + k * 3) % 5) < 2 and k < d - 1
            elif end == 'clip':
                cut = k < (t / h) * d
            elif end == 'fade':
                cut = (j + k) % 2 == 0 and k < d - 1
            elif end == 'bead':
                cut = k == d - 2 and abs(t - mid) < mid * 0.55
            elif end == 'step':
                cut = (k < d // 2 + 1 and abs(t - mid) > mid * 0.4) or (k == 0)
            if cut:
                g[j][x + k] = '5'
                g[j][x + w - 1 - k] = '5'


def _foot(g, x, y, w, h, pat, zoom):
    s = 2 if zoom else 1
    for j in range(y, y + h):
        for i in range(x, x + w):
            u, v = i - x, j - y
            ch = None
            if pat == 'beads':
                if v in (h // 2 - 1, h // 2) and (u % (4 * s)) in range(1, 1 + s + 1):
                    ch = '1' if v == h // 2 - 1 else '4'
            elif pat == 'laurel':
                m = u % (6 * s)
                if (v == h // 2 and m < 4 * s) or (v == h // 2 - 1 and s <= m < 3 * s) or (v == h // 2 + 1 and 2 * s <= m < 5 * s):
                    ch = '4' if v != h // 2 - 1 else '2'
            elif pat == 'saw':
                m = u % (4 * s)
                if v >= h - 1 - (m if m < 2 * s else 4 * s - m) // s - (1 if zoom else 0) - 1:
                    ch = '5'
            elif pat == 'wave':
                m = u % (6 * s)
                wy = [0, 0, 1, 2, 2, 1][m // s] if True else 0
                if v == h // 2 - 1 + wy:
                    ch = '4'
                if v == h // 2 - 2 + wy and zoom:
                    ch = '2'
            elif pat == 'crack':
                path = [(0.1, 1), (0.2, 3), (0.3, 2), (0.42, 4), (0.55, 2), (0.62, 3), (0.75, 1), (0.9, 3)]
                for k in range(len(path) - 1):
                    (a, b), (c, d) = path[k], path[k + 1]
                    if a * w <= u < c * w:
                        t = (u - a * w) / max(1, (c - a) * w)
                        yy = round((b + (d - b) * t) * (h - 1) / 4)
                        if v == yy:
                            ch = '5'
            elif pat == 'hourglass':
                m = u % (6 * s)
                c = 6 * s // 2
                vv = v - (h - 1) / 2.0
                if abs(m - c + 0.5) <= abs(vv) * (1.6 if zoom else 1.2) + 0.2 and abs(vv) <= (h - 1) / 2.0 and m > 0:
                    ch = '4'
                if abs(vv) >= (h - 1) / 2.0 - 0.01 and 1 <= m <= 2 * c - 1:
                    ch = '5'
            elif pat == 'cloud':
                m = u % (8 * s)
                arc = [2, 1, 0, 0, 1, 2, 3, 3][m // s] if h > 2 else [1, 0, 0, 0, 1, 1, 1, 1][m // s]
                if v == min(h - 1, arc):
                    ch = '2' if m // s in (2, 3) else '4'
            elif pat == 'rays':
                m = u % (4 * s)
                if m < s and v >= (h - 1) // 2:
                    ch = '2'
                if m < s and v == h - 1:
                    ch = '4'
            elif pat == 'chevron':
                m = u % (6 * s)
                if v == abs(m // s - 3) * (h - 1) // 3 and m // s != 3:
                    ch = '5'
            elif pat == 'ticket':
                if v == h // 2 and (u // s) % 3 == 0:
                    ch = '5'
            elif pat == 'stars':
                m = u % (10 * s)
                if (m < s and v == h // 2) or (v == h // 2 and s <= m < 2 * s and zoom) or (m == s and abs(v - h // 2) == 1):
                    ch = '1'
            if ch:
                g[j][i] = ch


def card_frame(t, geo):
    """A whole card frame of type t (or 'Back' for a plain back pattern is separate) at geometry geo."""
    w, h = geo['w'], geo['h']
    zoom = geo.get('zoom', w > 60)
    corner, end, foot, _ = SHAPE[t]
    g = _blank(w, h, '3')
    # the frame tones: light top left, shade bottom right (a two pixel bevel on the zoom card)
    b = 2 if zoom else 1
    for j in range(h):
        for i in range(w):
            if i <= b or j <= b:
                g[j][i] = '2'
            if i <= b - 1 or j <= b - 1:
                g[j][i] = '1' if (i == 1 or j == 1) and zoom else '2'
            if i >= w - 1 - b or j >= h - 1 - b:
                g[j][i] = '4'
    # the keyline
    for i in range(w):
        g[0][i] = 'A'
        g[h - 1][i] = 'A'
    for j in range(h):
        g[j][0] = 'A'
        g[j][w - 1] = 'A'
    # plates
    x, y, pw, ph = geo['title']
    _plate(g, x, y, pw, ph)
    x, y, pw, ph = geo['pic']
    _rect(g, x - 1, y - 1, pw + 2, ph + 2, 'A')
    _rect(g, x, y, pw, ph, '.')
    x, y, pw, ph = geo['body']
    _plate(g, x, y, pw, ph)
    if 'strip' in geo:
        x, y, pw, ph = geo['strip']
        _plate(g, x, y, pw, ph)
    # a tone 5 cut line round the plates (so the plates sit into the frame)
    for key in ('title', 'body') + (('strip',) if 'strip' in geo else ()):
        x, y, pw, ph = geo[key]
        for i in range(x - 1, x + pw + 1):
            if g[y - 1][i] not in 'A.':
                g[y - 1][i] = '5'
            if g[y + ph][i] not in 'A.':
                g[y + ph][i] = '4' if g[y + ph][i] != 'A' else 'A'
        for j in range(y, y + ph):
            if g[j][x - 1] != 'A':
                g[j][x - 1] = '5'
            if g[j][x + pw] != 'A':
                g[j][x + pw] = '4'
    x, y, pw, ph = geo['band']
    _band(g, x, y, pw, ph, end, zoom)
    x, y, pw, ph = geo['foot']
    _foot(g, x, y, pw, ph, foot, zoom)
    # corners: cut away, then put the keyline on the new edge
    r = geo['corner']
    cut = set()
    for j in range(r + 4):
        for i in range(r + 4):
            if _corner_cut(corner, r, i, j):
                for (ci, cj) in ((i, j), (w - 1 - i, j), (i, h - 1 - j), (w - 1 - i, h - 1 - j)):
                    cut.add((ci, cj))
    for (i, j) in cut:
        g[j][i] = '.'
    if cut:
        add = []
        for (i, j) in cut:
            for di, dj in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                ii, jj = i + di, j + dj
                if 0 <= ii < w and 0 <= jj < h and (ii, jj) not in cut and g[jj][ii] != '.':
                    add.append((ii, jj))
        for (i, j) in add:
            g[j][i] = 'A'
    return [''.join(r) for r in g]


def card_back(geo):
    """The card back: a woodblock lattice of diamonds round a sun medallion, in a seat's tone row."""
    w, h = geo['w'], geo['h']
    zoom = w > 60
    g = _blank(w, h, '3')
    for j in range(h):
        for i in range(w):
            if i == 0 or j == 0 or i == w - 1 or j == h - 1:
                g[j][i] = 'A'
            elif i <= 1 + zoom or j <= 1 + zoom:
                g[j][i] = '2'
            elif i >= w - 2 - zoom or j >= h - 2 - zoom:
                g[j][i] = '4'
    m = 4 if not zoom else 8
    # inner panel with a lattice
    for j in range(m, h - m):
        for i in range(m, w - m):
            if i in (m, w - m - 1) or j in (m, h - m - 1):
                g[j][i] = '5'
            else:
                s = 6 if not zoom else 10
                u, v = (i - m) % s, (j - m) % s
                if u == v or u == s - 1 - v:
                    g[j][i] = '4'
                else:
                    g[j][i] = '3'
    # the medallion: a sun with eight rays
    cx, cy = (w - 1) / 2.0, (h - 1) / 2.0
    R = 9 if not zoom else 22
    for j in range(h):
        for i in range(w):
            dx, dy = i - cx, j - cy
            d = (dx * dx + dy * dy) ** 0.5
            if d <= R + 1.0 and d > R:
                g[j][i] = 'A'
            elif d <= R:
                g[j][i] = '2'
                if d <= R * 0.45 + 0.5:
                    g[j][i] = '1'
                    if d > R * 0.45 - 0.6:
                        g[j][i] = 'A'
                else:
                    import math
                    a = (math.degrees(math.atan2(dy, dx)) + 360) % 45
                    if a < 10 or a > 35:
                        g[j][i] = '1'
                    elif d > R - 1.2:
                        g[j][i] = '4'
    # round the corners by 2 (all backs)
    for (i, j) in ((0, 0), (1, 0), (0, 1), (w - 1, 0), (w - 2, 0), (w - 1, 1), (0, h - 1), (1, h - 1), (0, h - 2), (w - 1, h - 1), (w - 2, h - 1), (w - 1, h - 2)):
        g[j][i] = '.'
    for (i, j) in ((1, 1), (w - 2, 1), (1, h - 2), (w - 2, h - 2)):
        g[j][i] = 'A'
    return [''.join(r) for r in g]


def empty_slot(geo):
    """An empty pile: a dashed outline of the card in Slot, 2 on 2 off, round corners; the title is drawn dim on it."""
    w, h = geo['w'], geo['h']
    g = _blank(w, h)
    for i in range(2, w - 2):
        if (i // 2) % 2 == 0:
            g[0][i] = 'A'
            g[h - 1][i] = 'A'
    for j in range(2, h - 2):
        if (j // 2) % 2 == 0:
            g[j][0] = 'A'
            g[j][w - 1] = 'A'
    for (i, j) in ((1, 1), (w - 2, 1), (1, h - 2), (w - 2, h - 2)):
        g[j][i] = 'A'
    return [''.join(r) for r in g]


def card_back_shadow(geo):
    """Rising Sun: the back of a Shadow card. Night instead of day: the field is the seat row's tone 5 with rows of tone 4 waves,
    a frame of tone 3 cloud bars top and bottom, and a crescent moon medallion (tones 1 and 2) in place of the sun. It reads as a
    different card from the back alone, in every seat row and in grey (it is much darker than the plain back)."""
    import math
    w, h = geo['w'], geo['h']
    zoom = w > 60
    g = _blank(w, h, '5')
    for j in range(h):
        for i in range(w):
            if i == 0 or j == 0 or i == w - 1 or j == h - 1:
                g[j][i] = 'A'
            elif i <= 1 + zoom or j <= 1 + zoom:
                g[j][i] = '3'
            elif i >= w - 2 - zoom or j >= h - 2 - zoom:
                g[j][i] = '4'
    m = 4 if not zoom else 8
    # the field: rows of waves, each a sine of tone 4
    step = 5 if not zoom else 8
    for j in range(m, h - m):
        for i in range(m, w - m):
            if i in (m, w - m - 1) or j in (m, h - m - 1):
                g[j][i] = '3'
                continue
            row = (j - m) // step
            yy = (j - m) % step
            wave = int(round((math.sin((i + row * 3) * math.pi / (3 if not zoom else 5)) + 1) * (1 if not zoom else 1.5)))
            if yy == wave:
                g[j][i] = '4'
    # cloud bars across the top and bottom of the field
    for cy in (m + (6 if not zoom else 14), h - m - (7 if not zoom else 15)):
        for i in range(m + 1, w - m - 1):
            u = (i - m) % (14 if not zoom else 28)
            top = 0 if u < (8 if not zoom else 16) else 1
            for dy in range(top, 2 if not zoom else 4):
                g[cy + dy][i] = '3'
            g[cy + (2 if not zoom else 4)][i] = '4' if g[cy + (2 if not zoom else 4)][i] != '3' else '3'
    # the medallion: a dark disc with a crescent moon and two stars
    cx, cy = (w - 1) / 2.0, (h - 1) / 2.0
    R = 9 if not zoom else 22
    for j in range(h):
        for i in range(w):
            dx, dy = i - cx, j - cy
            d = (dx * dx + dy * dy) ** 0.5
            if R < d <= R + 1.0:
                g[j][i] = 'A'
            elif d <= R:
                g[j][i] = '5'
                d2 = ((dx - R * 0.42) ** 2 + (dy + R * 0.22) ** 2) ** 0.5
                if d <= R * 0.72 and d2 > R * 0.6:
                    g[j][i] = '1' if dx < -R * 0.2 and dy < 0 else '2'
                elif d > R - 1.2:
                    g[j][i] = '4'
    for sx, sy in ((0.5, -0.45), (0.3, 0.5)):
        i, j = int(round(cx + sx * R)), int(round(cy + sy * R))
        g[j][i] = '1'
        if zoom:
            for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                g[j + b][i + a] = '2'
    for (i, j) in ((0, 0), (1, 0), (0, 1), (w - 1, 0), (w - 2, 0), (w - 1, 1), (0, h - 1), (1, h - 1), (0, h - 2), (w - 1, h - 1), (w - 2, h - 1), (w - 1, h - 2)):
        g[j][i] = '.'
    for (i, j) in ((1, 1), (w - 2, 1), (1, h - 2), (w - 2, h - 2)):
        g[j][i] = 'A'
    return [''.join(r) for r in g]
