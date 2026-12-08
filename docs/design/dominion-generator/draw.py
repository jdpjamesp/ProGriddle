"""Drawing helpers shared by the previews: canvas, sprites, cards, text."""
from lib import Canvas, text_width, small_width
from palette import C, T, NAMED, hx, TONE
from pic import PIC_HEX
import frames as F
import ui as U
import pictures as P

CARD = {c[0]: c for c in P.CARDS}
_pic_cache = {}


def colour_of(spr, ch, row=None):
    if ch in spr.legend and spr.legend[ch]:
        return C(spr.legend[ch])
    return T(row or spr.row, int(ch))


def put(cv, spr, x, y, row=None, dim=False):
    for j, line in enumerate(spr.rows):
        for i, ch in enumerate(line):
            if ch != '.':
                c = colour_of(spr, ch, row)
                if dim and (i + j) % 2 == 0:
                    c = C('Desk Dark')
                cv.put(x + i, y + j, c)


def rows_put(cv, rows, x, y, cmap):
    for j, line in enumerate(rows):
        for i, ch in enumerate(line):
            if ch != '.':
                cv.put(x + i, y + j, cmap(ch))


FR_LEG = {'A': 'Ink', 'B': 'Paper', 'C': 'Paper Shade', 'D': 'Paper Light'}
_frames = {}


def frame_rows(t, zoom):
    k = (t, zoom)
    if k not in _frames:
        _frames[k] = F.card_frame(t, F.ZOOM if zoom else F.TABLE)
    return _frames[k]


def frame_cmap(row):
    return lambda ch: T(row, int(ch)) if ch.isdigit() else C(FR_LEG[ch])


def pic_rows(kind, zoom):
    k = (kind, zoom)
    if k not in _pic_cache:
        _pic_cache[k] = P.draw(kind, P.LARGE if zoom else P.SMALL)
    return _pic_cache[k]


GLANCE = {
    'Copper': [('+1', 'coin')], 'Silver': [('+2', 'coin')], 'Gold': [('+3', 'coin')],
    'Estate': [('1', 'vp')], 'Duchy': [('3', 'vp')], 'Province': [('6', 'vp')], 'Curse': [('-1', 'vp')],
    'Cellar': [('+1', 'action'), ('SWAP', None)], 'Moat': [('+2', 'card'), ('SAFE', None)],
    'Village': [('+1', 'card'), ('+2', 'action')], 'Woodcutter': [('+1', 'buy'), ('+2', 'coin')],
    'Workshop': [('GAIN', None), ('4', 'coin')], 'Smithy': [('+3', 'card')],
    'Militia': [('+2', 'coin'), ('HIT', None)], 'Remodel': [('TRASH', None), ('+2', None)],
    'Market': [('+1', 'card'), ('+1', 'action'), ('+1', 'buy'), ('+1', 'coin')],
    'CouncilRoom': [('+4', 'card'), ('+1', 'buy')],
}

RULES = {
    'Copper': ['WORTH 1 COIN.'], 'Silver': ['WORTH 2 COINS.'], 'Gold': ['WORTH 3 COINS.'],
    'Estate': ['1 VICTORY POINT.'], 'Duchy': ['3 VICTORY POINTS.'], 'Province': ['6 VICTORY POINTS.'],
    'Curse': ['MINUS 1 VICTORY', 'POINT.'],
    'Cellar': ['+1 ACTION', '', 'DISCARD ANY NUMBER', 'OF CARDS, THEN DRAW', 'THAT MANY.'],
    'Moat': ['+2 CARDS', '', 'WHEN ANOTHER PLAYER', 'ATTACKS, YOU MAY', 'SHOW THIS FROM YOUR', 'HAND TO BE SAFE.'],
    'Village': ['+1 CARD', '+2 ACTIONS'],
    'Woodcutter': ['+1 BUY', '+2 COINS'],
    'Workshop': ['GAIN A CARD', 'COSTING UP TO 4.'],
    'Smithy': ['+3 CARDS'],
    'Militia': ['+2 COINS', '', 'EACH OTHER PLAYER', 'DISCARDS DOWN TO 3', 'CARDS IN HAND.'],
    'Remodel': ['TRASH A CARD FROM', 'YOUR HAND. GAIN A', 'CARD COSTING UP TO', '2 MORE THAN IT.'],
    'Market': ['+1 CARD', '+1 ACTION', '+1 BUY', '+1 COIN'],
    'CouncilRoom': ['+4 CARDS', '+1 BUY', '', 'EACH OTHER PLAYER', 'DRAWS A CARD.'],
}


def type_line(types):
    return '-'.join(t.upper() for t in types)


def draw_card(cv, kind, x, y, zoom=False, dim=False, lock=False, **rs):
    if kind not in CARD:
        import draw_rs
        return draw_rs.draw_card_rs(cv, kind, x, y, zoom, dim, lock, **rs)
    k, title, types, cost, f = CARD[kind]
    t = F.frame_type(types)
    geo = F.ZOOM if zoom else F.TABLE
    rows_put(cv, frame_rows(t, zoom), x, y, frame_cmap(t))
    px, py, pw, ph = geo['pic']
    rows_put(cv, pic_rows(kind, zoom), x + px, y + py, lambda ch: hx(PIC_HEX[ch]))
    ink = C('Ink')
    tx, ty, tw, th = geo['title']
    if zoom:
        put(cv, U.ALL['cost_16'], x + 7, y + 6)
        cv.text(str(cost), x + 7 + 5, y + 6 + 5, ink)
        w = (len(title) * 4 - 1) * 2
        big_small(cv, title, x + 26 + (95 - w) // 2, y + 9, ink)
        # rules text
        lines = RULES[kind]
        if 'Victory' in types or 'Curse' in types:
            vp = {'Estate': '1', 'Duchy': '3', 'Province': '6', 'Curse': '-1'}[kind]
            bw = text_width(vp, 3) + 4 + 16
            bx = x + 64 - bw // 2
            cv.text(vp, bx, y + 108, ink, 3)
            put(cv, U.ALL['vp'], bx + text_width(vp, 3) + 4, y + 111)
            put(cv, U.ALL['vp'], bx + text_width(vp, 3) + 4, y + 111)
            cv.text(lines[0] if kind != 'Curse' else 'MINUS 1 POINT.', x + 64 - text_width(lines[0] if kind != 'Curse' else 'MINUS 1 POINT.') // 2, y + 138, ink)
        elif 'Treasure' in types:
            v = {'Copper': '1', 'Silver': '2', 'Gold': '3'}[kind]
            bx = x + 64 - (16 + 4 + text_width(v, 3)) // 2
            put(cv, U.ALL['cost_16'], bx, y + 109)
            cv.text(v, bx + 20, y + 106, ink, 3)
            cv.text(lines[0], x + 64 - text_width(lines[0]) // 2, y + 138, ink)
        else:
            for i, s in enumerate(lines):
                if not s:
                    continue
                cv.text(s, x + 64 - text_width(s) // 2, y + 104 + 9 * i, ink)
            # a hairline rule between the plus lines and the rest
            if '' in lines:
                i = lines.index('')
                for xx in range(x + 40, x + 88):
                    cv.put(xx, y + 104 + 9 * i + 3, C('Rule'))
        # type band
        bx, by, bw, bh = geo['band']
        icons = [U.TYPE_ICON[tt] for tt in types]
        s = type_line(types)
        total = len(icons) * 9 + 2 + text_width(s)
        cx = x + 64 - total // 2
        for ic in icons:
            put(cv, U.ALL['icon_' + ic], cx, y + by + 2)
            cx += 9
        if F.BAND_TEXT[t] == 'Ink':
            cv.text(s, cx + 2, y + by + 3, C('Ink'))
        else:
            shadow_text(cv, s, cx + 2, y + by + 3, T(t, 5), C('Paper'))
    else:
        w = len(title) * 4 - 1
        cv.small(title, x + 3 + (50 - w) // 2, y + 6, ink)
        put(cv, U.ALL['cost_13'], x + 5, y + 47)
        cv.small(str(cost), x + 5 + 5, y + 47 + 4, ink)
        glance(cv, kind, x + 20, y + 45)
        bx, by, bw, bh = geo['band']
        icons = [U.TYPE_ICON[t]]
        word = t.upper()
        total = len(icons) * 8 + 1 + (len(word) * 4 - 1)
        cx = x + 28 - total // 2
        for ic in icons:
            put(cv, U.ALL['icon_' + ic], cx, y + by + 1)
            cx += 8
        if F.BAND_TEXT[t] == 'Ink':
            cv.small(word, cx + 1, y + by + 3, C('Ink'))
        else:
            cv.small(word, cx + 2, y + by + 4, T(t, 5))
            cv.small(word, cx + 1, y + by + 3, C('Paper'))
    if dim:
        checker(cv, x + px, y + py, pw, ph, C('Desk Dark'))
    if lock:
        put(cv, U.ALL['lock'], x + 8, y + 48)


def shadow_text(cv, s, x, y, shade, colour):
    cv.text(s, x + 1, y + 1, shade)
    cv.text(s, x, y, colour)


def big_small(cv, s, x, y, colour):
    """The 3 x 5 font at 2x (zoom card titles)."""
    from font import SMALL
    cx = x
    for ch in s:
        rows = SMALL.get(ch.upper(), SMALL[' ']).split(',')
        for r in range(5):
            for c in range(3):
                if rows[r][c] == '#':
                    cv.rect(cx + c * 2, y + r * 2, 2, 2, colour)
        cx += 8


def glance(cv, kind, x, y):
    """The glance line in the price strip, x from card x + 20 to + 51 (32 px), two rows at y + 3 and y + 9 if needed."""
    toks = GLANCE[kind]
    ink = C('Ink')
    rows = [toks] if len(toks) <= 2 and sum(tw(t) for t in toks) + 3 * (len(toks) - 1) <= 31 else [toks[:2], toks[2:]]
    if len(rows) == 1 and len(toks) == 2 and sum(tw(t) for t in toks) + 3 > 31:
        rows = [toks[:1], toks[1:]]
    big = len(toks) == 1
    if big:
        s, ic = toks[0]
        w = len(s) * 6 - 1 + (2 + 8 if ic else 0)
        cx = x + (32 - w) // 2
        cv.text(s, cx, y + 4, ink)
        if ic:
            put(cv, U.ALL['coin_1'] if ic == 'coin' else (U.ALL['vp'] if ic == 'vp' else U.ALL['tok_' + ic]), cx + len(s) * 6 + 1, y + 4)
        return
    ys = [y + 5] if len(rows) == 1 else [y + 2, y + 9]
    for r, yy in zip(rows, ys):
        w = sum(tw(t) for t in r) + 3 * (len(r) - 1)
        cx = x + (32 - w) // 2
        for s, ic in r:
            cv.small(s, cx, yy, ink)
            cx += len(s) * 4
            if ic:
                put(cv, U.ALL['tok_' + ic], cx, yy)
                cx += 6
            cx += 2


def tw(t):
    s, ic = t
    return len(s) * 4 - 1 + (6 if ic else 0)


def checker(cv, x, y, w, h, c, phase=0):
    for j in range(y, y + h):
        for i in range(x, x + w):
            if (i + j + phase) % 2 == 0:
                cv.put(i, j, c)


def card_back(cv, x, y, seat_row='Back', zoom=False):
    rows = F.card_back(F.ZOOM if zoom else F.TABLE)
    rows_put(cv, rows, x, y, frame_cmap(seat_row))
