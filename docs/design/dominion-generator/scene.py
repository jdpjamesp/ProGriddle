"""The screens: the layout numbers (final, used by the previews and printed in the design file) and the drawing rules."""
from lib import Canvas, text_width
from palette import C, T
import draw as D
import ui as U

W, H = 800, 480
TITLE_TEXT = 'HEARTHOLD'   # the game's name is a text constant; the working title stays in the file names

# ---------------------------------------------------------------------------------------------------- layout (final)
CARD_W, CARD_H = 56, 80
FIXED = {  # the 7 fixed piles: top left of the top card
    'Copper': (8, 16), 'Estate': (72, 16),
    'Silver': (8, 108), 'Duchy': (72, 108),
    'Gold': (8, 200), 'Province': (72, 200),
    'Curse': (40, 292),
}
KING_X = [148 + 64 * i for i in range(5)]
KING_Y = [16, 108]
PLATES = [(476, 8 + 44 * i) for i in range(4)]    # 196 x 40 each
PLATE_W, PLATE_H = 196, 40
TRASH = (728, 16)
BTN_DETAILS = (680, 120, 112, 20)
BTN_HELP = (680, 146, 112, 20)
STATUS = (148, 196, 644, 48)
BTN_AUTO = (664, 200, 124, 18)
BTN_END = (664, 221, 124, 19)
PHASES = [(456 + 64 * i, 201, 60, 13) for i in range(3)]
INPLAY = (148, 252, 412, 120)
LOG = (568, 252, 224, 120)
MAT_SUPPLY = [(4, 4, 466, 192), (4, 196, 136, 182)]
MAT_YOU = (4, 380, 792, 96)
DECK = (8, 392)
DISCARD = (72, 392)
HAND_X0, HAND_X1, HAND_Y = 148, 792, 392
INPLAY_CARDS = (156, 270)


def hand_xs(n):
    """Left x of each hand card: pitch 64 up to 10 cards, then they overlap evenly into 644 px."""
    if n <= 10:
        return [HAND_X0 + 64 * i for i in range(n)]
    pitch = (HAND_X1 - HAND_X0 - 4 - CARD_W) / (n - 1)
    return [HAND_X0 + int(pitch * i) for i in range(n)]


def inplay_xs(n):
    if n <= 6:
        return [INPLAY_CARDS[0] + 60 * i for i in range(n)]
    pitch = (INPLAY[0] + INPLAY[2] - 8 - CARD_W - INPLAY_CARDS[0]) / (n - 1)
    return [INPLAY_CARDS[0] + int(pitch * i) for i in range(n)]


# ---------------------------------------------------------------------------------------------------- the backdrop
def _h(a, b):
    return (a * 73856093 ^ b * 19349663) & 0xffff


def backdrop(cv, mats=True):
    cv.rect(0, 0, W, H, C('Desk'))
    # walnut grain: long streaks, 1 px tall, of Desk Grain; a few of Desk Dark
    for y in range(H):
        x = -(_h(y, 7) % 90)
        while x < W:
            ln = 30 + _h(x, y) % 120
            if _h(y, x) % 3 == 0:
                for i in range(max(0, x), min(W, x + ln)):
                    cv.put(i, y, C('Desk Grain'))
            elif _h(y, x) % 11 == 0:
                for i in range(max(0, x), min(W, x + ln // 3)):
                    cv.put(i, y, C('Desk Dark'))
            x += ln + 10
    for i in range(W):
        cv.put(i, 0, C('Desk Dark'))
        cv.put(i, H - 1, C('Desk Dark'))
    if mats:
        mat(cv, MAT_SUPPLY)
        mat(cv, [MAT_YOU])


def mat(cv, rects):
    """A tooled leather mat (one rect or an L of two): Mat fill, a Mat Light top and left edge, Desk Dark bottom and
    right edge, and a row of Mat Stud dots every 4 px, 3 px inside the edge."""
    inside = set()
    for (x, y, w, h) in rects:
        for j in range(y, y + h):
            for i in range(x, x + w):
                inside.add((i, j))
    for (i, j) in inside:
        cv.put(i, j, C('Mat'))
    for (i, j) in inside:
        if (i - 1, j) not in inside or (i, j - 1) not in inside:
            cv.put(i, j, C('Mat Light'))
        elif (i + 1, j) not in inside or (i, j + 1) not in inside:
            cv.put(i, j, C('Desk Dark'))
    for (i, j) in inside:
        edge3 = any((i + a, j + b) not in inside for a in (-3, 0, 3) for b in (-3, 0, 3))
        edge2 = any((i + a, j + b) not in inside for a in (-2, 0, 2) for b in (-2, 0, 2))
        if edge3 and not edge2 and (i + j) % 4 == 0:
            cv.put(i, j, C('Mat Stud'))


# ---------------------------------------------------------------------------------------------------- panels and buttons
def panel(cv, x, y, w, h, title=None, fill='Panel 3'):
    cv.rect(x, y, w, h, C(fill))
    for i in range(x, x + w):
        cv.put(i, y, C('Ink'))
        cv.put(i, y + h - 1, C('Ink'))
        cv.put(i, y + 1, C('Panel 1'))
        cv.put(i, y + h - 2, C('Panel 5'))
    for j in range(y, y + h):
        cv.put(x, j, C('Ink'))
        cv.put(x + w - 1, j, C('Ink'))
        if 0 < j - y < h - 1:
            cv.put(x + 1, j, C('Panel 1'))
            cv.put(x + w - 2, j, C('Panel 5'))
    if title:
        cv.rect(x + 2, y + 2, w - 4, 11, C('Panel 2'))
        for i in range(x + 2, x + w - 2):
            cv.put(i, y + 13, C('Panel 5'))
        cv.small(title, x + 6, y + 5, C('Brass 2'))


def button(cv, x, y, w, h, label, state='normal', primary=False, k=1):
    """Buttons: Ink outline; face, top left highlight and bottom right shade from the Button row (Lit row if primary).
    hover: face one tone lighter and a Lit 3 outline; pressed: the face and label 1 px down right, no highlight;
    disabled: Panel row face, Text Dim label, no outline highlight."""
    row = 'Lit' if primary else 'Button'
    if state == 'disabled':
        face, hi, lo, txt, out = C('Panel 2'), C('Panel 1'), C('Panel 4'), C('Text Dim'), C('Ink')
    elif state == 'hover':
        face, hi, lo, txt, out = T(row, 1 if primary else 1), T(row, 1), T(row, 3), C('Ink'), C('Lit 3')
        if primary:
            face = T(row, 2)
    elif state == 'pressed':
        face, hi, lo, txt, out = T(row, 3), T(row, 3), T(row, 3), C('Ink'), C('Ink')
    else:
        face, hi, lo, txt, out = T(row, 2 if not primary else 3), T(row, 1), T(row, 4), C('Ink'), C('Ink')
    cv.rect(x, y, w, h, out)
    cv.rect(x + 1, y + 1, w - 2, h - 2, face)
    if state == 'pressed':
        cv.rect(x + 1, y + 1, w - 2, 1, T(row, 4))
        cv.rect(x + 1, y + 1, 1, h - 2, T(row, 4))
    else:
        cv.rect(x + 1, y + 1, w - 2, 1, hi)
        cv.rect(x + 1, y + 1, 1, h - 2, hi)
        cv.rect(x + 1, y + h - 2, w - 2, 1, lo)
        cv.rect(x + w - 2, y + 1, 1, h - 2, lo)
    if state != 'disabled' and state != 'pressed':
        # the drop shadow under a raised button: one row of Desk Dark under it
        cv.rect(x + 1, y + h, w - 1, 1, C('Desk Dark'))
    off = 1 if state == 'pressed' else 0
    tw = text_width(label, k)
    cv.text(label, x + (w - tw) // 2 + off, y + (h - 7 * k) // 2 + off, txt, k)


def badge(cv, x, y, n, low=2, dim=False):
    """The count badge: 11 x 13 (1 digit) or 17 x 13 (2 digits); a Badge plate, a Badge Rim line, the digits 5 x 7.
    Its top right corner goes at the card's (x + 58, y - 4) so it overhangs the card corner by 2 px and 4 px."""
    s = str(n)
    w = 11 if len(s) == 1 else 17
    x = x - w + 1
    cv.rect(x, y, w, 13, C('Ink'))
    cv.rect(x + 1, y + 1, w - 2, 11, C('Badge Rim'))
    cv.rect(x + 2, y + 2, w - 4, 9, C('Badge'))
    col = C('Text Dim') if dim or n == 0 else (C('Text Warn') if n <= low else C('Text'))
    cv.text(s, x + 3, y + 3, col)
    return x


def shadow(cv, x, y, w, h):
    cv.rect(x + 2, y + h, w - 1, 1, C('Dim Shadow'))
    cv.rect(x + w, y + 2, 1, h - 1, C('Dim Shadow'))


def ring(cv, x, y, w, h, colour, d=1, dotted=False):
    for i in range(x - d, x + w + d):
        for j in (y - d, y + h - 1 + d):
            if not dotted or (i + j) % 2 == 0:
                cv.put(i, j, colour)
    for j in range(y - d, y + h + d):
        for i in (x - d, x + w - 1 + d):
            if not dotted or (i + j) % 2 == 0:
                cv.put(i, j, colour)


def pile(cv, kind, x, y, count, state='normal', back_row='Back'):
    """A supply pile: the stack (count 1: none; 2 to 5: one card edge at +2, +2; 6 or more: two, at +2 and +4),
    the top card, the count badge. state: normal, afford (Lit ring), dear (padlock, picture dimmed), empty, hover."""
    if count == 0:
        D.rows_put(cv, D.F.empty_slot(D.F.TABLE), x, y, lambda ch: C('Slot'))
        k, title, *_ = D.CARD[kind]
        w = len(title) * 4 - 1
        cv.small(title, x + 28 - (w + 1) // 2, y + 34, C('Slot'))
        cv.small('EMPTY', x + 19, y + 42, C('Slot'))
        badge(cv, x + 58, y - 4, 0)
        return
    layers = 0 if count == 1 else (1 if count <= 5 else 2)
    for k in range(layers, 0, -1):
        lx, ly = x + 2 * k, y + 2 * k
        cv.rect(lx, ly, CARD_W, CARD_H, C('Ink'))
        cv.rect(lx + 1, ly + 1, CARD_W - 2, CARD_H - 2, C('Back 4') if k == 1 else C('Back 5'))
    shadow(cv, x + 2 * layers, y + 2 * layers, CARD_W, CARD_H)
    D.draw_card(cv, kind, x, y, dim=(state == 'dear'), lock=(state == 'dear'))
    if state == 'afford':
        ring(cv, x, y, CARD_W, CARD_H, C('Glow'), 1)
        ring(cv, x, y, CARD_W, CARD_H, C('Glow Dim'), 2, dotted=True)
    elif state == 'hover':
        ring(cv, x, y, CARD_W, CARD_H, C('Hover'), 1)
    elif state == 'grey':
        D.checker(cv, x, y, CARD_W, CARD_H, C('Desk Dark'))
    badge(cv, x + 58, y - 4, count)


def hand_card(cv, kind, x, y, state='normal'):
    """A card in hand: playable (raised 4, Lit ring, dotted outer ring), not playable (picture dimmed, no ring),
    selected (raised 8, Select ring 2 px, tick), hover (raised 2, Hover ring), cannot (Danger ring and the nope mark)."""
    lift = {'playable': 4, 'selected': 8, 'hover': 2}.get(state, 0)
    y -= lift
    shadow(cv, x, y + lift // 2, CARD_W, CARD_H)
    D.draw_card(cv, kind, x, y, dim=(state in ('unplayable', 'grey')))
    if state == 'playable':
        ring(cv, x, y, CARD_W, CARD_H, C('Glow'), 1)
        ring(cv, x, y, CARD_W, CARD_H, C('Glow Dim'), 2, dotted=True)
    elif state == 'selected':
        ring(cv, x, y, CARD_W, CARD_H, C('Select'), 1)
        ring(cv, x, y, CARD_W, CARD_H, C('Glow'), 2)
        D.put(cv, U.ALL['tick'], x + 44, y + 3)
    elif state == 'hover':
        ring(cv, x, y, CARD_W, CARD_H, C('Hover'), 1)
    elif state == 'cannot':
        ring(cv, x, y, CARD_W, CARD_H, C('Danger'), 1)
        D.put(cv, U.ALL['nope'], x + 44, y + 3)
    elif state == 'grey':
        D.checker(cv, x, y, CARD_W, CARD_H, C('Desk Dark'))


def back_card(cv, x, y, row):
    shadow(cv, x, y, CARD_W, CARD_H)
    D.card_back(cv, x, y, row)


def stack_of_backs(cv, x, y, count, row, label):
    layers = 0 if count <= 1 else (1 if count <= 5 else 2)
    if count == 0:
        D.rows_put(cv, D.F.empty_slot(D.F.TABLE), x, y, lambda ch: C('Slot'))
    else:
        for k in range(layers, 0, -1):
            cv.rect(x + 2 * k, y + 2 * k, CARD_W, CARD_H, C('Ink'))
            cv.rect(x + 2 * k + 1, y + 2 * k + 1, CARD_W - 2, CARD_H - 2, T(row, 5 if k == 2 else 4))
        back_card(cv, x, y, row)
    badge(cv, x + 58, y - 4, count, low=-1)


def discard_pile(cv, x, y, count, top, row):
    layers = 0 if count <= 1 else (1 if count <= 5 else 2)
    if count == 0:
        D.rows_put(cv, D.F.empty_slot(D.F.TABLE), x, y, lambda ch: C('Slot'))
    else:
        for k in range(layers, 0, -1):
            cv.rect(x + 2 * k, y + 2 * k, CARD_W, CARD_H, C('Ink'))
            cv.rect(x + 2 * k + 1, y + 2 * k + 1, CARD_W - 2, CARD_H - 2, T(row, 4))
        shadow(cv, x + 2 * layers, y + 2 * layers, CARD_W, CARD_H)
        D.draw_card(cv, top, x, y)
    badge(cv, x + 58, y - 4, count, low=-1)


def label(cv, s, x, y, colour='Text Dim'):
    cv.small(s, x, y, C(colour))


# ---------------------------------------------------------------------------------------------------- plates
PEOPLE = {1: ('YOU', 'you'), 2: ('RICH', 'greedy'), 3: ('MARY', 'cautious'), 4: ('BRIAN', 'scheming')}


def plate(cv, seat, x, y, score, hand, deck, disc, state=(), think=False):
    """A player plate, 196 x 40. state: any of 'current', 'viewed', 'waiting'."""
    row = 'Seat %d' % seat
    name, kind = PEOPLE[seat]
    current = 'current' in state
    viewed = 'viewed' in state
    fill = 'Panel 2' if viewed else 'Panel 3'
    panel(cv, x, y, PLATE_W, PLATE_H, fill=fill)
    # the seat strip: 4 px of the seat colour down the left edge, tones 2 to 4
    for j in range(y + 1, y + PLATE_H - 1):
        cv.put(x + 1, j, T(row, 2))
        cv.put(x + 2, j, T(row, 3))
        cv.put(x + 3, j, T(row, 3))
        cv.put(x + 4, j, T(row, 4))
    # the portrait in an Ink frame on the seat colour
    cv.rect(x + 8, y + 7, 26, 26, C('Ink'))
    cv.rect(x + 9, y + 8, 24, 24, T(row, 5))
    D.put(cv, U.ALL['face_%s%s' % (kind, '_think' if think else '')], x + 9, y + 8)
    cv.text(name, x + 40, y + 7, C('Text') if not current else C('Text Hi'))
    # the score: VP icon and the score at 2x, right aligned at x + 189
    s = str(score)
    sw = text_width(s, 2)
    cv.text(s, x + 189 - sw, y + 5, C('Text Warn') if score < 0 else C('Text'), 2)
    D.put(cv, U.ALL['vp'], x + 189 - sw - 11, y + 8)
    # counts: hand, deck, discard, 12 x 12 icons, 3 x 5 numbers? no: 5 x 7, dim
    for k, (ic, n) in enumerate((('hand', hand), ('deck', deck), ('discard', disc))):
        ix = x + 40 + k * 40
        D.put(cv, U.ALL['ico_' + ic], ix, y + 22)
        cv.text(str(n), ix + 14, y + 25, C('Text Dim') if not viewed else C('Text'))
    if current:
        ring(cv, x, y, PLATE_W, PLATE_H, C('Lit 3'), 0)
        ring(cv, x, y, PLATE_W, PLATE_H, C('Lit 4'), 1)
        D.put(cv, U.ALL['lamp_1'], x + 178, y + 24)
    if viewed:
        # the viewed tab: a seat coloured arrow pointing into the plate from the left, 4 x 9
        for k in range(4):
            for j in range(y + 15 + k, y + 24 - k):
                cv.put(x - 4 + k, j, T(row, 3) if k else C('Ink'))
    if 'waiting' in state:
        for i in range(x - 1, x + PLATE_W + 1):
            for j in (y - 1, y + PLATE_H):
                if (i // 3) % 2 == 0:
                    cv.put(i, j, C('Lit 1'))
        for j in range(y - 1, y + PLATE_H + 1):
            for i in (x - 1, x + PLATE_W):
                if (j // 3) % 2 == 0:
                    cv.put(i, j, C('Lit 1'))


# ---------------------------------------------------------------------------------------------------- the status bar
def status_bar(cv, actions, buys, coins, phase, hint, who=None, hint_col='Text', end_label='END ACTIONS', auto='normal',
               end='normal', cnt_changed=()):
    x, y, w, h = STATUS
    panel(cv, x, y, w, h)
    cx = x + 8
    if who:
        cv.text(who, cx, y + 6, C('Text Hi'))
        cx += text_width(who) + 8
    for k, n, word in (('action', actions, 'ACTION' if actions == 1 else 'ACTIONS'), ('buy', buys, 'BUY' if buys == 1 else 'BUYS'),
                       ('coin', coins, None)):
        D.put(cv, U.ALL['cnt_%s_%d' % (k, 2 if k in cnt_changed else 1)], cx, y + 5)
        cx += 16
        s = str(n)
        cv.text(s, cx, y + 4, C('Text Hi') if k == 'coin' else C('Text'), 2)
        cx += text_width(s, 2) + 4
        if word:
            cv.text(word, cx, y + 11, C('Text Dim'))
            cx += text_width(word) + 8
            # the separator: a 1 x 9 rule of Panel 1
            cv.rect(cx, y + 6, 1, 11, C('Panel 1'))
            cx += 9
    # the phase tracker
    for i, (px, py, pw, ph) in enumerate(PHASES):
        name = ['ACTION', 'BUY', 'CLEANUP'][i]
        st = 'lit' if i == phase else ('done' if i < phase else 'unlit')
        chip(cv, px, py, pw, ph, name, st)
        if i < 2:
            cv.small('>', px + pw + 1, py + 4, C('Text Dim'))
    # the hint line: a lamp bullet and the sentence
    cv.rect(x + 8, y + 32, 5, 5, C('Ink'))
    cv.rect(x + 9, y + 33, 3, 3, C(hint_col if hint_col != 'Text' else 'Lit 3'))
    cv.text(hint, x + 18, y + 31, C(hint_col))
    bx, by, bw, bh = BTN_AUTO
    button(cv, bx, by, bw, bh, 'AUTOPLAY TREASURES', auto)
    bx, by, bw, bh = BTN_END
    button(cv, bx, by, bw, bh, end_label, end, primary=True)


def chip(cv, x, y, w, h, name, st):
    """A phase chip, 60 x 13. lit: Lit 3 face, Ink text, a 3 x 3 Ink dot before it; done: Panel 4 face, Text Dim text and a
    struck line through; unlit: Panel 2 face, Text Dim text."""
    if st == 'lit':
        cv.rect(x, y, w, h, C('Ink'))
        cv.rect(x + 1, y + 1, w - 2, h - 2, C('Lit 3'))
        cv.rect(x + 1, y + 1, w - 2, 1, C('Lit 1'))
        cv.rect(x + 1, y + h - 2, w - 2, 1, C('Lit 4'))
        tw = text_width(name)
        cv.rect(x + (w - tw) // 2 - 6, y + 5, 3, 3, C('Ink'))
        cv.text(name, x + (w - tw) // 2 + 1, y + 3, C('Ink'))
    else:
        cv.rect(x, y, w, h, C('Ink'))
        cv.rect(x + 1, y + 1, w - 2, h - 2, C('Panel 4') if st == 'done' else C('Panel 2'))
        tw = text_width(name)
        cv.text(name, x + (w - tw) // 2 + 1, y + 3, C('Text Dim'))
        if st == 'done':
            cv.rect(x + (w - tw) // 2, y + 6, tw + 2, 1, C('Text Dim'))


# ---------------------------------------------------------------------------------------------------- the log
def log(cv, lines, title='LOG'):
    x, y, w, h = LOG
    panel(cv, x, y, w, h, title)
    for i, (seat, s, kind) in enumerate(lines[-8:]):
        yy = y + 18 + 12 * i
        newest = i == len(lines[-8:]) - 1
        if seat:
            cv.rect(x + 6, yy + 1, 5, 5, C('Ink'))
            cv.rect(x + 7, yy + 2, 3, 3, T('Seat %d' % seat, 3))
        col = {'gain': 'Text Good', 'attack': 'Text Warn', 'turn': 'Brass 2'}.get(kind, 'Text' if newest else 'Text Dim')
        if newest and kind not in ('gain', 'attack'):
            col = 'Text'
        cv.text(s, x + 14, yy, C(col))
    # the scroll arrows (the log can be scrolled back with the wheel or these)
    D.put(cv, U.ALL['arrow_up'], x + w - 11, y + 3)


# ---------------------------------------------------------------------------------------------------- the zoom
def zoom_at(cv, kind, x, y):
    # the shadow: a 50 percent checker of Desk Dark, 4 px right and down
    D.checker(cv, x + 4, y + 4, 128, 176, C('Desk Dark'))
    D.draw_card(cv, kind, x, y, zoom=True)


ZOOM_RIGHT = (660, 196)
ZOOM_LEFT = (12, 196)


def zoom_place(cx, cy):
    """The zoom has two fixed spots, so it never jumps about: a hovered card whose centre is left of x = 400 shows its zoom
    at the right spot (660, 196), over the buttons and the log; any other card at the left spot (12, 196), over the
    lower fixed piles. The zoom shows 250 ms after the pointer rests on a card (at once on a right click) and goes
    when the pointer leaves the card."""
    return ZOOM_RIGHT if cx + CARD_W // 2 < 400 else ZOOM_LEFT


def dim_all(cv, x=0, y=0, w=W, h=H):
    D.checker(cv, x, y, w, h, C('Desk Dark'))


# ---------------------------------------------------------------------------------------------------- the whole table
KINGDOM = ['Cellar', 'Moat', 'Village', 'Woodcutter', 'Workshop', 'Smithy', 'Militia', 'Remodel', 'Market', 'CouncilRoom']


def supply(cv, counts, states=None):
    states = states or {}
    for k, (x, y) in FIXED.items():
        pile(cv, k, x, y, counts.get(k, 10), states.get(k, 'normal'))
    for i, k in enumerate(KINGDOM):
        x, y = KING_X[i % 5], KING_Y[i // 5]
        pile(cv, k, x, y, counts.get(k, 10), states.get(k, 'normal'))


def right_column(cv, plates, trash_count=0, trash_top=None):
    for seat, args in plates:
        x, y = PLATES[seat - 1]
        plate(cv, seat, x, y, *args)
    tx, ty = TRASH
    if trash_count:
        discard_pile(cv, tx, ty, trash_count, trash_top, 'Back')
    else:
        D.rows_put(cv, D.F.empty_slot(D.F.TABLE), tx, ty, lambda ch: C('Slot'))
        D.put(cv, U.ALL['trash_empty'], tx + 16, ty + 28)
        badge(cv, tx + 58, ty - 4, 0)
    cv.small('TRASH', tx + 28 - 9, ty + 84 + 4, C('Text Dim'))
    button(cv, *BTN_DETAILS, label='CARDS IN SUPPLY')
    button(cv, *BTN_HELP, label='HELP AND RULES')


def your_area(cv, hand, deck, disc, disc_top, row='Seat 1', viewed_name=None, inplay=()):
    label(cv, 'DECK', DECK[0] + 2, 384)
    label(cv, 'DISCARD', DISCARD[0] + 2, 384)
    stack_of_backs(cv, DECK[0], DECK[1], deck, row, 'DECK')
    discard_pile(cv, DISCARD[0], DISCARD[1], disc, disc_top, row)
