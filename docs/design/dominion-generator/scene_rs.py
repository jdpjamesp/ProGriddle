"""Rising Sun on the table: the Prophecy and Events in the log panel, Debt on the status bar, plates and piles, Shadow cards in
the deck, Durations from an earlier turn, the 11th pile, the card Riverboat sets aside. The classic table (scene.py) is untouched:
a classic game never calls anything here."""
from lib import text_width
from palette import C, T
import draw as D
import draw_rs as DR
import scene as S
import ui as U
import ui_rs as R

# ---------------------------------------------------------------------------------------------------- layout (final)
RS_PANEL = S.LOG                       # (568, 252) 224 x 120: in a Rising Sun game the log panel holds the Prophecy and Events
PROPHECY_STRIP = (572, 256, 216, 30)   # the Prophecy across the top
EVENT_SLOTS = [(570, 290), (682, 290)]  # two table size landscape cards, 108 x 60
EVENT_SLOTS_NO_PROPHECY = [(570, 256), (682, 256)]
LOG_LINE_X = 582                       # log text; the seat bullet at 574
BTN_PAY = (544, 221, 112, 19)          # PAY DEBT, left of the main button, on the same row
FIXED_11 = {'Curse': (8, 292), 'extra': (72, 292)}  # one Prophecy adds an 11th kingdom pile: the Curse moves left
IN_DECK_LABEL_Y = 382
LAND_ZOOM_SPOT = (300, 236)            # a hovered Event or Prophecy zooms here, over the in play panel (256 x 136)


def clip(s, px):
    n = max(0, (px + 1) // 6)
    return s if len(s) <= n else s[:max(0, n - 2)] + '..'


def log_lines(cv, lines, y0, count, x1=790, pitch=12):
    x = S.LOG[0]
    for i, (seat, s, kind) in enumerate(lines[-count:]):
        yy = y0 + pitch * i
        newest = i == len(lines[-count:]) - 1
        if seat:
            cv.rect(x + 6, yy + 1, 5, 5, C('Ink'))
            cv.rect(x + 7, yy + 2, 3, 3, T('Seat %d' % seat, 3))
        col = {'gain': 'Text Good', 'attack': 'Text Warn', 'turn': 'Brass 2', 'sun': 'Omen 2', 'debt': 'Debt Text'}.get(kind, 'Text' if newest else 'Text Dim')
        cv.text(clip(s, x1 - LOG_LINE_X - 10), LOG_LINE_X, yy, C(col))


def prophecy_strip(cv, kind, suns_left, suns_of, awake=False):
    """The Prophecy across the top of the panel: a slip in the Prophecy row (Omen row once awake), a paper plate with the eye icon
    and the name, the state word on the right, then the Sun tokens and the count (asleep) or the rule in 3 x 5 (awake)."""
    x, y, w, h = PROPHECY_STRIP
    row = 'Omen' if awake else 'Prophecy'
    cv.rect(x, y, w, h, C('Ink'))
    cv.rect(x + 1, y + 1, w - 2, h - 2, T(row, 3))
    cv.rect(x + 1, y + 1, w - 2, 1, T(row, 2))
    cv.rect(x + 1, y + h - 2, w - 2, 1, T(row, 4))
    cv.rect(x + 3, y + 3, w - 6, h - 6, C('Paper'))
    cv.rect(x + 3, y + 3, w - 6, 1, C('Paper Light'))
    cv.rect(x + 3, y + h - 4, w - 6, 1, C('Paper Shade'))
    name = DR.RS_CARD[kind][1]
    DR.put(cv, DR.sprite('icon_sun' if awake else 'icon_eye'), x + 6, y + 5)
    cv.text(name, x + 16, y + 5, C('Ink'))
    if awake:
        # the stamp: IN FORCE in Paper on a rose plate, and rays over the slip's top edge
        s = 'IN FORCE'
        sw = len(s) * 4 + 5
        cv.rect(x + w - 6 - sw, y + 4, sw, 9, C('Ink'))
        cv.rect(x + w - 5 - sw, y + 5, sw - 2, 7, T('Omen', 4))
        cv.small(s, x + w - 3 - sw, y + 6, C('Paper'))
        rule = ' '.join(l for l in DR.RULES_RS[kind] if l)
        n = (w - 12) // 4
        cv.small(rule[:n - 2] + '..' if len(rule) > n else rule, x + 6, y + 18, C('Ink'))
        for i in range(0, w, 8):
            cv.put(x + i + 4, y - 1, T('Omen', 2))
            cv.put(x + i + 4, y - 2, T('Omen', 1))
    else:
        s = 'ASLEEP'
        cv.small(s, x + w - 6 - (len(s) * 4 - 1), y + 6, T('Prophecy', 4))
        pitch = 11 if suns_of <= 10 else 9
        for i in range(suns_of):
            DR.put(cv, DR.sprite('sun_1' if i < suns_left else 'sun_0'), x + 6 + pitch * i, y + 16, 'Omen')
        s = '%d OF %d SUNS LEFT' % (suns_left, suns_of)
        cv.small(s, x + w - 6 - (len(s) * 4 - 1), y + 19, C('Ink'))


def rs_panel(cv, prophecy=None, suns=(5, 5), awake=False, events=(), lines=(), event_states=None):
    """The log panel of a Rising Sun game. Up to two Events (table size landscape cards), the Prophecy strip, and the newest log lines
    under them; the arrow at the top right opens the full log as before."""
    x, y, w, h = RS_PANEL
    S.panel(cv, x, y, w, h)
    event_states = event_states or {}
    top = y + 4
    if prophecy:
        prophecy_strip(cv, prophecy, suns[0], suns[1], awake)
        top = y + 38
    slots = EVENT_SLOTS if prophecy else EVENT_SLOTS_NO_PROPHECY
    for (ex, ey), ev in zip(slots, events):
        st = event_states.get(ev, 'normal')
        D.draw_card(cv, ev, ex, ey, dim=(st in ('dear', 'grey')))
        if st == 'afford':
            S.ring(cv, ex, ey, 108, 60, C('Glow'), 1)
            S.ring(cv, ex, ey, 108, 60, C('Glow Dim'), 2, dotted=True)
        elif st == 'hover':
            S.ring(cv, ex, ey, 108, 60, C('Hover'), 1)
        elif st == 'dear':
            DR.put(cv, DR.sprite('lock'), ex + 58, ey + 17)
        elif st == 'owe':
            D.checker(cv, ex + 4, ey + 14, 48, 28, C('Desk Dark'))
            DR.put(cv, DR.sprite('owe'), ex + 58, ey + 17)
    if len(events) == 1:
        ex, ey = slots[1]
        for i, s in enumerate(('EVENTS: BUY ONE', 'WITH A BUY. IT IS', 'NOT A CARD: IT', 'NEVER JOINS YOUR', 'DECK.')):
            cv.small(s, ex + 6, ey + 6 + 9 * i, C('Text Dim'))
    if events and prophecy:
        # under a Prophecy and Events: the two newest lines, 10 px apart, at rows 351 and 361
        log_lines(cv, list(lines), 351, 2, x1=774, pitch=10)
    else:
        if events:
            top = slots[0][1] + 64
        count = max(1, ((y + h - 4) - top + 5) // 12)
        log_lines(cv, list(lines), y + h - 6 - 12 * count + 5, count, x1=774)
    D.put(cv, U.ALL['arrow_up'], x + w - 11, y + h - 11)


# ---------------------------------------------------------------------------------------------------- the status bar with Debt
def status_bar_rs(cv, actions, buys, coins, debt, phase, hint, who=None, hint_col='Text', end_label='END ACTIONS', auto='normal',
                  end='normal', pay='normal', cnt_changed=()):
    S.status_bar(cv, actions, buys, coins, phase, hint, who, hint_col, end_label, auto, end, cnt_changed)
    x, y, w, h = S.STATUS
    if debt:
        # the same sentence, one more term: | [debt] 3 DEBT, after the coins
        cx = x + 8 + (text_width(who) + 8 if who else 0)
        for n, word in ((actions, 'ACTION' if actions == 1 else 'ACTIONS'), (buys, 'BUY' if buys == 1 else 'BUYS')):
            cx += 16 + text_width(str(n), 2) + 4 + text_width(word) + 8 + 9
        cx += 16 + text_width(str(coins), 2) + 4 + 4
        cv.rect(cx, y + 6, 1, 11, C('Panel 1'))
        cx += 9
        DR.put(cv, R.RS['cnt_debt_%d' % (2 if 'debt' in cnt_changed else 1)], cx, y + 5)
        cx += 16
        cv.text(str(debt), cx, y + 4, C('Text Warn'), 2)
        cx += text_width(str(debt), 2) + 4
        cv.text('DEBT', cx, y + 11, C('Text Dim'))
    bx, by, bw, bh = BTN_PAY
    if debt or pay != 'hidden':
        S.button(cv, bx, by, bw, bh, 'PAY DEBT', pay if debt else 'disabled')


def plate_rs(cv, seat, x, y, score, hand, deck, disc, state=(), think=False, debt=0):
    S.plate(cv, seat, x, y, score, hand, deck, disc, state, think)
    if debt:
        DR.put(cv, R.RS['debt_9'], x + 150, y + 23)
        cv.text(str(debt), x + 161, y + 25, C('Text Warn'))


# ---------------------------------------------------------------------------------------------------- piles
def pile_rs(cv, kind, x, y, count, state='normal', debt_on_pile=0, slip=None):
    """A supply pile of a Rising Sun game: as S.pile, plus 'owe' (you have Debt: dimmed, the owe mark on the coin), the Debt a
    Prophecy has put on the pile (the 13 x 13 diamond with its number on the picture's top left corner, so the count badge and the
    cost stay clear), and Riverboat's set aside card as a paper slip across the bottom of the picture."""
    S.pile(cv, kind, x, y, count, 'dear' if state == 'owe' else state)
    if state == 'owe':
        # the padlock that S.pile drew is replaced by the owe mark
        D.put(cv, U.ALL['cost_13'], x + 5, y + 47)
        cv.small(str(D.CARD[kind][3]) if kind in D.CARD else str(DR.RS_CARD[kind][3]), x + 10, y + 51, C('Ink'))
        DR.put(cv, R.RS['owe'], x + 8, y + 48)
    if debt_on_pile:
        DR.put(cv, R.RS['debt_13'], x + 2, y + 12)
        cv.small(str(debt_on_pile), x + 7, y + 16, C('Debt Text'))
    if slip:
        sx, sy = x - 2, y + 33
        title = DR.SHORT.get(slip, DR.RS_CARD[slip][1] if slip in DR.RS_CARD else D.CARD[slip][1])
        cv.rect(sx, sy, 60, 11, C('Ink'))
        t = 'Action'
        cv.rect(sx + 1, sy + 1, 58, 9, C('Paper'))
        cv.rect(sx + 1, sy + 1, 3, 9, T(t, 3))
        cv.rect(sx + 56, sy + 1, 3, 9, T(t, 3))
        cv.small(title, sx + 30 - (len(title) * 4 - 1) // 2, sy + 3, C('Ink'))
        # the cord that ties the slip to the boat
        cv.put(sx + 30, sy - 1, C('Ink'))
        cv.put(sx + 30, sy - 2, C('Ink'))


def supply_rs(cv, kingdom, counts, states=None, eleven=False, debt_piles=None, slip=None):
    states = states or {}
    debt_piles = debt_piles or {}
    fixed = dict(S.FIXED)
    if eleven:
        fixed['Curse'] = FIXED_11['Curse']
    for k, (x, y) in fixed.items():
        pile_rs(cv, k, x, y, counts.get(k, 10), states.get(k, 'normal'), debt_piles.get(k, 0))
    for i, k in enumerate(kingdom[:10]):
        x, y = S.KING_X[i % 5], S.KING_Y[i // 5]
        pile_rs(cv, k, x, y, counts.get(k, 10), states.get(k, 'normal'), debt_piles.get(k, 0), slip if k == 'Riverboat' else None)
    if eleven and len(kingdom) > 10:
        k = kingdom[10]
        x, y = FIXED_11['extra']
        pile_rs(cv, k, x, y, counts.get(k, 10), states.get(k, 'normal'), debt_piles.get(k, 0))
        cv.small('PROPHECY', x + 12, y - 7, T('Prophecy', 2))


# ---------------------------------------------------------------------------------------------------- your area
def deck_shadow_mark(cv, count, x=None, y=None):
    """Shadow cards in the deck: a Shadow badge on the deck's bottom left corner, the mirror of the count badge at its top right:
    20 x 13, Ink, a Shadow 2 rim, a Shadow 5 plate, the moon icon and the count in 5 x 7 Paper. Its bottom left corner overhangs
    the card by 2 px left and 4 px down."""
    x = S.DECK[0] if x is None else x
    y = S.DECK[1] if y is None else y
    bx, by = x - 2, y + 71
    w = 20 if count < 10 else 26
    cv.rect(bx, by, w, 13, C('Ink'))
    cv.rect(bx + 1, by + 1, w - 2, 11, T('Shadow', 2))
    cv.rect(bx + 2, by + 2, w - 4, 9, T('Shadow', 5))
    DR.put(cv, DR.sprite('icon_moon'), bx + 3, by + 3)
    cv.text(str(count), bx + 12, by + 3, C('Paper'))


def stack_of_backs_rs(cv, x, y, count, row, top_shadow=False, shadows=0):
    """The deck of a Rising Sun game: as S.stack_of_backs, but the top card shows the Shadow back when it is a Shadow card, and
    the Shadow badge counts the Shadow cards inside."""
    S.stack_of_backs(cv, x, y, count, row, 'DECK')
    if top_shadow and count:
        D.rows_put(cv, D.F.card_back_shadow(D.F.TABLE), x, y, D.frame_cmap(row))
        S.badge(cv, x + 58, y - 4, count, low=-1)
    if shadows:
        deck_shadow_mark(cv, shadows, x, y)


def in_deck(cv, cards, x0, states=None):
    """Shadow cards waiting in your deck, after the hand: a dashed Shadow 2 frame 4 px round them, IN DECK above it (3 x 5,
    Shadow 2), each card playable or not like a hand card, drawn with a 1 px Shadow 1 tick at its top left so it reads as
    'from the deck' even when it is lifted."""
    states = states or {}
    n = len(cards)
    x1 = x0 + 64 * (n - 1) + 56
    y0, y1 = S.HAND_Y - 4, S.HAND_Y + 80 + 3
    for i in range(x0 - 4, x1 + 4):
        if (i // 3) % 2 == 0:
            cv.put(i, y0 - 1, T('Shadow', 2))
            cv.put(i, y1, T('Shadow', 2))
    for j in range(y0 - 1, y1 + 1):
        if (j // 3) % 2 == 0:
            cv.put(x0 - 4, j, T('Shadow', 2))
            cv.put(x1 + 3, j, T('Shadow', 2))
    for i, k in enumerate(cards):
        S.hand_card(cv, k, x0 + 64 * i, S.HAND_Y, states.get(i, 'normal'))
    # the label sits on the frame's top edge, over a gap cut in it (drawn last, so a lifted card never covers it)
    cv.rect(x0 - 2, IN_DECK_LABEL_Y - 2, 32, 8, C('Mat'))
    cv.small('IN DECK', x0, IN_DECK_LABEL_Y - 1, T('Shadow', 1))


def in_play_rs(cv, earlier, now, title='IN PLAY'):
    """The in play panel with Durations still working from an earlier turn: they stand at the left, each with a Duration 2 tab
    over its top edge (an hourglass on a 13 x 7 tab), then a dotted Duration 3 rule, then this turn's cards. LAST TURN in 3 x 5
    under them."""
    x, y, w, h = S.INPLAY
    S.panel(cv, x, y, w, h, title)
    cy = S.INPLAY_CARDS[1]
    cx = S.INPLAY_CARDS[0]
    for k in earlier:
        S.shadow(cv, cx, cy, 56, 80)
        D.draw_card(cv, k, cx, cy)
        cv.rect(cx + 21, cy - 5, 15, 8, C('Ink'))
        cv.rect(cx + 22, cy - 4, 13, 7, T('Duration', 2))
        DR.put(cv, DR.sprite('icon_hourglass'), cx + 25, cy - 4)
        cx += 60
    if earlier:
        cv.small('LAST TURN', S.INPLAY_CARDS[0] + (60 * len(earlier) - 4) // 2 - 17, cy + 86, T('Duration', 2))
        for j in range(cy - 2, cy + 92, 2):
            cv.put(cx + 1, j, T('Duration', 3))
        cx += 8
    for k in now:
        S.shadow(cv, cx, cy, 56, 80)
        D.draw_card(cv, k, cx, cy)
        cx += 60
