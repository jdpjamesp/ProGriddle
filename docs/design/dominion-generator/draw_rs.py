"""Rising Sun cards: the four new portrait frames, the landscape Events and Prophecies, Debt costs, three type lines.
draw.draw_card hands any Rising Sun card to draw_card_rs, so a classic card is drawn exactly as before."""
from lib import text_width
from palette import C, T, hx
from pic import PIC_HEX
import frames as F
import ui as U
import ui_rs as R
import pictures as P

RS_CARD = {c[0]: c for c in P.RISING}
# a table card has room for 12 letters; these are the short titles the game already uses (CardInfo:ShortTitle)
SHORT = {'ImperialEnvoy': 'IMP. ENVOY', 'RusticVillage': 'RUSTIC VILL.', 'MountainShrine': 'MT. SHRINE'}
DEBT = P.DEBT
_frames = {}


def sprite(name):
    return U.ALL[name] if name in U.ALL else R.RS[name]


def type_icon(t):
    return U.TYPE_ICON[t] if t in U.TYPE_ICON else R.RS_TYPE_ICON[t]


def frame_rows(t, geo_name):
    k = (t, geo_name)
    if k not in _frames:
        geo = {'table': F.TABLE, 'zoom': F.ZOOM, 'land_table': F.LAND_TABLE, 'land_zoom': F.LAND_ZOOM}[geo_name]
        _frames[k] = F.card_frame(t, geo)
    return _frames[k]


def landscape(kind):
    return RS_CARD[kind][2][0] in ('Event', 'Prophecy')


# ---------------------------------------------------------------------------------------------------- the words (placeholders)
# Rules text: our own placeholder wording, for layout only (the owner writes the final text). Zoom portrait: 6 lines of 18 letters.
# Landscape zoom: 9 lines of 20 letters. Each list is the lines as drawn.
RULES_RS = {
    'Alley': ['+1 CARD', '+1 ACTION', '', 'DISCARD A CARD.', '', 'SHADOW: PLAYABLE', 'FROM YOUR DECK.'],
    'Aristocrat': ['A BONUS FOR HOW', 'MANY ARISTOCRATS', 'YOU HAVE IN PLAY:', '1 OR 5: +3 COINS', '2 OR 6: +3 ACTIONS', '3 OR 7: +3 CARDS'],
    'Artist': ['+1 ACTION', '', '+1 CARD FOR EACH', 'CARD YOU HAVE ONE', 'COPY OF IN PLAY.'],
    'Change': ['TRASH A CARD. GAIN', 'ONE THAT COSTS', 'MORE, TAKE DEBT FOR', 'THE DIFFERENCE.'],
    'Craftsman': ['+2 ACTIONS', '+2 DEBT', '', 'GAIN A CARD', 'COSTING UP TO 5.'],
    'Daimyo': ['+1 CARD', '+1 ACTION', '', 'THE NEXT ACTION', 'YOU PLAY, PLAY IT', 'AGAIN.'],
    'Fishmonger': ['+1 BUY', '+1 COIN', '', 'SHADOW: PLAYABLE', 'FROM YOUR DECK.'],
    'GoldMine': ['+1 CARD', '+1 ACTION', '+1 BUY', '', 'YOU MAY GAIN A', 'GOLD AND +4 DEBT.'],
    'ImperialEnvoy': ['+5 CARDS', '+1 BUY', '+2 DEBT'],
    'Kitsune': ['CHOOSE TWO:', '+1 ACTION, +2', 'COINS, OTHERS GAIN', 'A CURSE, GAIN A', 'SILVER.', 'OMEN: TAKE A SUN.'],
    'Litter': ['+2 CARDS', '+2 ACTIONS', '+1 DEBT'],
    'MountainShrine': ['+2 COINS', '', 'TRASH UP TO A CARD', 'FROM YOUR HAND,', 'THEN DRAW 2.', 'OMEN: TAKE A SUN.'],
    'Ninja': ['+1 CARD', '', 'EACH OTHER PLAYER', 'DISCARDS DOWN TO 3', 'CARDS IN HAND.', 'SHADOW CARD.'],
    'Poet': ['+1 CARD', '+1 ACTION', '', 'REVEAL THE TOP', 'CARD, IF CHEAP,', 'PUT IT IN HAND.'],
    'Rice': ['+1 BUY. +1 COIN', 'PER TYPE AMONG', 'YOUR CARDS IN PLAY'],
    'RiceBroker': ['+1 ACTION', '', 'TRASH A CARD. IF', 'A TREASURE: +2', 'CARDS, IF AN', 'ACTION: +5 CARDS.'],
    'RiverShrine': ['+1 ACTION', '', 'TRASH UP TO 2.', 'AT THE END OF YOUR', 'BUYS, IF NONE, GAIN', 'A CARD UP TO 4.'],
    'Riverboat': ['AT THE START OF', 'YOUR NEXT TURN,', 'PLAY THE CARD SET', 'ASIDE BY THIS PILE,', 'LEAVING IT THERE.'],
    'Ronin': ['DRAW UNTIL YOU', 'HAVE 7 CARDS IN', 'HAND.', '', 'SHADOW: PLAYABLE', 'FROM YOUR DECK.'],
    'RootCellar': ['+3 CARDS', '+1 ACTION', '+3 DEBT'],
    'RusticVillage': ['+1 CARD', '+2 ACTIONS', '', 'YOU MAY DISCARD 2', 'CARDS FOR +1 CARD.', 'OMEN: TAKE A SUN.'],
    'Samurai': ['EACH OTHER PLAYER', 'DISCARDS DOWN TO 3', '(ONCE). AT THE', 'START OF EACH OF', 'YOUR TURNS: +1', 'COIN. IT STAYS OUT.'],
    'SnakeWitch': ['+1 CARD', '+1 ACTION', '', 'IF YOUR HAND HAS', 'NO TWINS, RETURN', 'THIS: OTHERS CURSE.'],
    'Tanuki': ['TRASH A CARD. GAIN', 'ONE COSTING UP TO', '2 MORE.', '', 'SHADOW: PLAYABLE', 'FROM YOUR DECK.'],
    'TeaHouse': ['+1 CARD', '+1 ACTION', '+2 COINS', '', 'OMEN: TAKE A SUN.'],
    'Artisan': ['GAIN A CARD TO', 'YOUR HAND COSTING', 'UP TO 5. PUT A', 'CARD FROM YOUR', 'HAND ONTO YOUR', 'DECK.'],
    'Harbinger': ['+1 CARD', '+1 ACTION', '', 'LOOK THROUGH YOUR', 'DISCARDS, PUT ONE', 'ONTO YOUR DECK.'],
    'Merchant': ['+1 CARD', '+1 ACTION', '', 'THE FIRST TIME YOU', 'PLAY A SILVER THIS', 'TURN, +1 COIN.'],
    'Poacher': ['+1 CARD', '+1 ACTION', '+1 COIN', '', 'DISCARD A CARD PER', 'EMPTY SUPPLY PILE.'],
    # events (landscape, 9 lines of 20)
    'Amass': ['IF YOU HAVE NO', 'ACTION CARDS IN', 'PLAY, GAIN AN ACTION', 'CARD COSTING UP TO', '5.'],
    'Asceticism': ['PAY ANY AMOUNT OF', 'COINS TO TRASH THAT', 'MANY CARDS FROM YOUR', 'HAND.'],
    'Continue': ['ONCE PER TURN: GAIN', 'A NON-ATTACK ACTION', 'CARD COSTING UP TO', '4. GO BACK TO YOUR', 'ACTION PHASE AND', 'PLAY IT. +1 ACTION', 'AND +1 BUY.'],
    'Credit': ['GAIN AN ACTION OR', 'TREASURE COSTING UP', 'TO 8. TAKE DEBT', 'EQUAL TO ITS COST.'],
    'Foresight': ['REVEAL CARDS FROM', 'YOUR DECK UNTIL YOU', 'REVEAL AN ACTION.', 'SET IT ASIDE AND', 'DISCARD THE REST.', 'PUT IT IN YOUR HAND', 'AT END OF TURN.'],
    'Gather': ['GAIN A CARD COSTING', 'EXACTLY 3, A CARD', 'COSTING EXACTLY 4,', 'AND A CARD COSTING', 'EXACTLY 5.'],
    'Kintsugi': ['TRASH A CARD FROM', 'YOUR HAND. IF YOU', 'HAVE EVER GAINED A', 'GOLD, GAIN A CARD', 'COSTING UP TO 2', 'MORE THAN IT.'],
    'Practice': ['YOU MAY PLAY AN', 'ACTION CARD FROM', 'YOUR HAND TWICE.'],
    'ReceiveTribute': ['IF YOU HAVE AT', 'LEAST 6 CARDS IN', 'PLAY, GAIN UP TO 3', 'ACTION CARDS WITH', 'DIFFERENT NAMES', 'THAT YOU DO NOT', 'HAVE IN PLAY.'],
    'SeaTrade': ['+1 CARD PER ACTION', 'CARD YOU HAVE IN', 'PLAY. TRASH UP TO', 'THAT MANY CARDS', 'FROM YOUR HAND.'],
    # prophecies
    'ApproachingArmy': ['AFTER YOU PLAY AN', 'ATTACK, +1 COIN.', '', 'SETUP: ONE MORE', 'ATTACK PILE IS', 'DEALT.'],
    'BidingTime': ['AT THE START OF YOUR', 'CLEANUP, SET ASIDE', 'YOUR HAND FACE DOWN.', 'AT THE START OF YOUR', 'NEXT TURN, PUT THOSE', 'CARDS INTO YOUR', 'HAND.'],
    'Bureaucracy': ['WHEN YOU GAIN A', 'CARD THAT DOES NOT', 'COST 0, GAIN A', 'COPPER.'],
    'DivineWind': ['WHEN THE LAST SUN', 'IS TAKEN, REMOVE', 'EVERY KINGDOM PILE', 'FROM THE SUPPLY AND', 'DEAL 10 NEW RANDOM', 'PILES.'],
    'Enlightenment': ['TREASURES ARE ALSO', 'ACTIONS. WHEN YOU', 'PLAY AN ACTION IN', 'YOUR ACTION PHASE,', 'INSTEAD OF WHAT IT', 'SAYS: +1 CARD AND', '+1 ACTION, AND', 'NOTHING ELSE THAT', 'IT SAYS HAPPENS.'],
    'FlourishingTrade': ['CARDS COST 1 LESS.', 'YOU MAY USE ACTION', 'PLAYS AS BUYS.'],
    'GoodHarvest': ['THE FIRST TIME YOU', 'PLAY EACH TREASURE', 'EACH TURN, FIRST +1', 'BUY AND +1 COIN.'],
    'GreatLeader': ['AFTER EACH ACTION', 'CARD YOU PLAY, IF', 'YOU HAVE NO ACTIONS', 'LEFT, +1 ACTION.'],
    'Growth': ['WHEN YOU GAIN A', 'TREASURE, GAIN A', 'CHEAPER CARD.'],
    'HarshWinter': ['WHEN YOU GAIN A', 'CARD IN YOUR BUY', 'PHASE, IF THERE IS', 'DEBT ON ITS PILE,', 'TAKE IT, ELSE PUT 2', 'DEBT ON THE PILE.'],
    'KindEmperor': ['AT THE START OF', 'YOUR TURN, AND AT', 'THE LAST SUN, GAIN', 'AN ACTION INTO YOUR', 'HAND.'],
    'Panic': ['WHEN YOU PLAY A', 'TREASURE, +2 BUYS.', 'WHEN YOU DISCARD', 'ONE FROM PLAY,', 'RETURN IT TO ITS', 'PILE.'],
    'Progress': ['WHEN YOU GAIN A', 'CARD, PUT IT ONTO', 'YOUR DECK.'],
    'RapidExpansion': ['WHEN YOU GAIN AN', 'ACTION OR TREASURE,', 'SET IT ASIDE, PLAY', 'IT AT THE START OF', 'YOUR NEXT TURN.'],
    'Sickness': ['AT THE START OF', 'YOUR TURN, CHOOSE:', 'GAIN A CURSE ONTO', 'YOUR DECK, OR', 'DISCARD 3 CARDS.'],
}

GLANCE_RS = {
    'Alley': [('+1', 'card'), ('+1', 'action')], 'Aristocrat': [('BONUS', None)], 'Artist': [('+1', 'action'), ('DRAW', None)],
    'Change': [('SWAP', None)], 'Craftsman': [('GAIN', None), ('+2', 'debt')], 'Daimyo': [('+1', 'card'), ('TWICE', None)],
    'Fishmonger': [('+1', 'buy'), ('+1', 'coin')], 'GoldMine': [('+1', 'card'), ('+1', 'action'), ('+1', 'buy')],
    'ImperialEnvoy': [('+5', 'card'), ('+2', 'debt')], 'Kitsune': [('PICK 2', None)],
    'Litter': [('+2', 'card'), ('+2', 'action'), ('+1', 'debt')], 'MountainShrine': [('+2', 'coin'), ('TRASH', None)],
    'Ninja': [('+1', 'card'), ('HIT', None)], 'Poet': [('+1', 'card'), ('+1', 'action')], 'Rice': [('+1', 'buy'), ('+?', 'coin')],
    'RiceBroker': [('+1', 'action'), ('TRADE', None)], 'RiverShrine': [('+1', 'action'), ('TRASH', None)],
    'Riverboat': [('NEXT', None), ('TURN', None)], 'Ronin': [('DRAW 7', None)],
    'RootCellar': [('+3', 'card'), ('+1', 'action'), ('+3', 'debt')], 'RusticVillage': [('+1', 'card'), ('+2', 'action')],
    'Samurai': [('HIT', None), ('+1', 'coin')], 'SnakeWitch': [('+1', 'card'), ('HIT', None)], 'Tanuki': [('TRADE', None)],
    'TeaHouse': [('+1', 'card'), ('+1', 'action'), ('+2', 'coin')], 'Artisan': [('GAIN 5', None)],
    'Harbinger': [('+1', 'card'), ('+1', 'action')], 'Merchant': [('+1', 'card'), ('+1', 'action')],
    'Poacher': [('+1', 'card'), ('+1', 'action'), ('+1', 'coin')],
    'Amass': [('GAIN', None)], 'Asceticism': [('TRASH', None)], 'Continue': [('AGAIN', None)], 'Credit': [('GAIN', None), ('DEBT', None)],
    'Foresight': [('FIND', None)], 'Gather': [('GAIN 3', None)], 'Kintsugi': [('TRASH', None)], 'Practice': [('TWICE', None)],
    'ReceiveTribute': [('GAIN 3', None)], 'SeaTrade': [('DRAW', None)],
}


# ---------------------------------------------------------------------------------------------------- drawing
def rows_put(cv, rows, x, y, cmap):
    for j, line in enumerate(rows):
        for i, ch in enumerate(line):
            if ch != '.':
                cv.put(x + i, y + j, cmap(ch))


FR_LEG = {'A': 'Ink', 'B': 'Paper', 'C': 'Paper Shade', 'D': 'Paper Light'}


def frame_cmap(row):
    return lambda ch: T(row, int(ch)) if ch.isdigit() else C(FR_LEG[ch])


def put(cv, spr, x, y, row=None):
    for j, line in enumerate(spr.rows):
        for i, ch in enumerate(line):
            if ch != '.':
                if ch in spr.legend and spr.legend[ch]:
                    c = C(spr.legend[ch])
                else:
                    c = T(row or spr.row, int(ch))
                cv.put(x + i, y + j, c)


def checker(cv, x, y, w, h, c, phase=0):
    for j in range(y, y + h):
        for i in range(x, x + w):
            if (i + j + phase) % 2 == 0:
                cv.put(i, j, c)


def big_small(cv, s, x, y, colour):
    from font import SMALL
    cx = x
    for ch in s:
        rows = SMALL.get(ch.upper(), SMALL[' ']).split(',')
        for r in range(5):
            for c in range(3):
                if rows[r][c] == '#':
                    cv.rect(cx + c * 2, y + r * 2, 2, 2, colour)
        cx += 8


def cost_badge(cv, kind, x, y, zoom):
    """The cost: the coin with its number, or the Debt diamond with its number (a card that costs both shows the coin, then the
    diamond 2 px right of it, overlapping its edge)."""
    k, title, types, cost, f = RS_CARD[kind]
    debt = DEBT.get(kind, 0)
    if zoom:
        if debt and not cost:
            put(cv, sprite('debt_16'), x, y)
            cv.text(str(debt), x + 5, y + 5, C('Debt Text'))
        else:
            put(cv, sprite('cost_16'), x, y)
            cv.text(str(cost), x + 5, y + 5, C('Ink'))
    else:
        if debt and not cost:
            put(cv, sprite('debt_13'), x, y)
            cv.small(str(debt), x + 5, y + 4, C('Debt Text'))
        else:
            put(cv, sprite('cost_13'), x, y)
            cv.small(str(cost), x + 5, y + 4, C('Ink'))


def tw(t):
    s, ic = t
    return len(s) * 4 - 1 + (6 if ic else 0)


def glance(cv, kind, x, y):
    """As draw.glance (32 px from x, rows at y + 3 and y + 9), with the Debt token."""
    toks = GLANCE_RS[kind]
    ink = C('Ink')
    rows = [toks] if len(toks) <= 2 and sum(tw(t) for t in toks) + 3 * (len(toks) - 1) <= 31 else [toks[:2], toks[2:]]
    if len(rows) == 1 and len(toks) == 2 and sum(tw(t) for t in toks) + 3 > 31:
        rows = [toks[:1], toks[1:]]
    if len(toks) == 1:
        s, ic = toks[0]
        w = len(s) * 6 - 1 + (2 + 8 if ic else 0)
        if w > 32:
            cv.small(s, x + (32 - (len(s) * 4 - 1)) // 2, y + 5, ink)
            return
        cx = x + (32 - w) // 2
        cv.text(s, cx, y + 4, ink)
        if ic:
            put(cv, sprite('coin_1') if ic == 'coin' else sprite('tok_' + ic), cx + len(s) * 6 + 1, y + 4)
        return
    ys = [y + 5] if len(rows) == 1 else [y + 2, y + 9]
    for r, yy in zip(rows, ys):
        w = sum(tw(t) for t in r) + 3 * (len(r) - 1)
        cx = x + (32 - w) // 2
        for s, ic in r:
            cv.small(s, cx, yy, ink)
            cx += len(s) * 4
            if ic:
                put(cv, sprite('tok_' + ic), cx, yy)
                cx += 6
            cx += 2


def band_types(types):
    """The types a band shows: Action is left out when another type is there and the full line would not fit (see draw_band)."""
    return types


def draw_band(cv, types, frame_t, x, y, geo, zoom, row):
    bx, by, bw, bh = geo['band']
    cx_mid = x + bx + bw // 2
    if zoom:
        line_types = list(types)
        s = '-'.join(t.upper() for t in line_types)
        total = len(line_types) * 9 + 2 + text_width(s)
        if total > 104:
            # three types, or ACTION-DURATION: ACTION and its scroll are left out (every such card is an Action)
            line_types = [t for t in types if t != 'Action']
            s = '-'.join(t.upper() for t in line_types)
            total = len(line_types) * 9 + 2 + text_width(s)
        cx = cx_mid - total // 2
        for t in line_types:
            put(cv, sprite('icon_' + type_icon(t)), cx, y + by + 2)
            cx += 9
        if F.BAND_TEXT[frame_t] == 'Ink':
            cv.text(s, cx + 2, y + by + 3, C('Ink'))
        else:
            cv.text(s, cx + 3, y + by + 4, T(row, 5))
            cv.text(s, cx + 2, y + by + 3, C('Paper'))
    else:
        # the frame's type first, then the other types that are not Action, as icons; the word is the frame's type
        icons = [frame_t] + [t for t in types if t not in (frame_t, 'Action')]
        word = frame_t.upper()
        total = len(icons) * 8 + 1 + (len(word) * 4 - 1)
        show_word = total <= bw - 6
        if not show_word:
            total = len(icons) * 8 - 1
        cx = cx_mid - total // 2
        for t in icons:
            put(cv, sprite('icon_' + type_icon(t)), cx, y + by + 1)
            cx += 8
        if show_word:
            if F.BAND_TEXT[frame_t] == 'Ink':
                cv.small(word, cx + 1, y + by + 3, C('Ink'))
            else:
                cv.small(word, cx + 2, y + by + 4, T(row, 5))
                cv.small(word, cx + 1, y + by + 3, C('Paper'))


def rules_lines(cv, lines, cx, y0, pitch=9):
    for i, s in enumerate(lines):
        if s:
            cv.text(s, cx - text_width(s) // 2, y0 + pitch * i, C('Ink'))
    if '' in lines:
        i = lines.index('')
        for xx in range(cx - 24, cx + 24):
            cv.put(xx, y0 + pitch * i + 3, C('Rule'))


def draw_card_rs(cv, kind, x, y, zoom=False, dim=False, lock=False, awake=False, suns=None):
    """A Rising Sun card. awake: a Prophecy whose rule is on (drawn in the Omen row). suns: (left, of) for a zoomed Prophecy."""
    k, title, types, cost, f = RS_CARD[kind]
    t = F.frame_type(types)
    row = 'Omen' if (t == 'Prophecy' and awake) else t
    land = landscape(kind)
    geo_name = ('land_' if land else '') + ('zoom' if zoom else 'table')
    geo = {'table': F.TABLE, 'zoom': F.ZOOM, 'land_table': F.LAND_TABLE, 'land_zoom': F.LAND_ZOOM}[geo_name]
    rows_put(cv, frame_rows(t, geo_name), x, y, frame_cmap(row))
    px, py, pw, ph = geo['pic']
    rows_put(cv, P.draw(kind, P.LARGE if zoom else P.SMALL), x + px, y + py, lambda ch: hx(PIC_HEX[ch]))
    ink = C('Ink')
    tx, ty, tww, th = geo['title']
    prophecy = t == 'Prophecy'
    if zoom:
        if not prophecy:
            cost_badge(cv, kind, x + 7, y + 6, True)
        lo, hi = (26, tx + tww - 2) if not prophecy else (tx + 4, tx + tww - 4)
        w = (len(title) * 4 - 1) * 2
        if w <= hi - lo:
            big_small(cv, title, x + lo + (hi - lo - w) // 2, y + 9, ink)
        else:
            # more than 12 letters on a portrait zoom: the 5 x 7 font at 1x, row 11
            cv.text(title, x + lo + (hi - lo - text_width(title)) // 2, y + 11, ink)
        if land:
            bx, by, bw, bh = geo['body']
            rules_lines(cv, RULES_RS[kind], x + bx + bw // 2, y + by + 3)
            sx, sy, sw, sh = geo['strip']
            if prophecy:
                left, of = suns or (5, 5)
                if awake:
                    s = 'IN FORCE'
                    cv.text(s, x + sx + (sw - text_width(s)) // 2, y + sy + 4, C('Ink'))
                else:
                    pitch = 11 if of <= 10 else 9
                    x0 = x + sx + (sw - (of * pitch - 2)) // 2
                    for i in range(of):
                        put(cv, sprite('sun_1' if i < left else 'sun_0'), x0 + i * pitch, y + sy + 3, 'Omen')
            else:
                s = 'BUY: USES 1 BUY'
                cv.small(s, x + sx + (sw - (len(s) * 4 - 1)) // 2, y + sy + 5, C('Ink'))
        else:
            lines = RULES_RS[kind]
            if 'Treasure' in types:
                v = '?'
                bx = x + 64 - (16 + 4 + text_width(v, 3)) // 2
                put(cv, sprite('cost_16'), bx, y + 106)
                cv.text(v, bx + 20, y + 103, ink, 3)
                rules_lines(cv, lines[2:], x + 64, y + 128)
            else:
                rules_lines(cv, lines[:6], x + 64, y + 104)
        draw_band(cv, types, t, x, y, geo, True, row)
    else:
        if not land:
            title = SHORT.get(kind, title)
        w = len(title) * 4 - 1
        cv.small(title, x + tx + (tww - w) // 2, y + 6, ink)
        if land:
            bx, by, bw, bh = geo['body']
            if prophecy:
                put(cv, sprite('sun_1'), x + bx + 4, y + by + 3, 'Omen')
                cv.small('SUNS', x + bx + 16, y + by + 5, ink)
                s = 'IN FORCE' if awake else 'ASLEEP'
                cv.small(s, x + bx + (bw - (len(s) * 4 - 1)) // 2, y + by + 18, C('Ink') if awake else T('Prophecy', 4))
            else:
                cost_badge(cv, kind, x + bx + 2, y + by + 2, False)
                glance(cv, kind, x + bx + 17, y + by - 1)
                cv.small('EVENT', x + bx + 4, y + by + 20, T('Event', 4))
        else:
            cost_badge(cv, kind, x + 5, y + 47, False)
            glance(cv, kind, x + 20, y + 45)
        draw_band(cv, types, t, x, y, geo, False, row)
    if dim:
        checker(cv, x + px, y + py, pw, ph, C('Desk Dark'))
    if lock:
        put(cv, sprite('lock'), x + 8, y + 48)
