"""The extra sheets: every interactive state, the other screens and dialogs, the effect frames."""
import os
import random
from lib import Canvas, text_width
from palette import C, T, SEATS
import draw as D
import scene as S
import ui as U
import preview as PV


# ==================================================================================================================== states
def states(path):
    cv = Canvas(800, 600, C('Desk'))
    S.backdrop(cv, mats=False)
    S.mat(cv, [(4, 4, 792, 196)])

    def cap(s, x, y):
        cv.small(s, x, y, C('Text Dim'))
    # row 1: hand card states
    hs = [('normal', 'NORMAL'), ('hover', 'HOVER'), ('playable', 'PLAYABLE'), ('unplayable', 'NOT PLAYABLE'),
          ('selected', 'SELECTED'), ('cannot', 'CANNOT'), ('grey', 'CANNOT CHOOSE')]
    for i, (st, name) in enumerate(hs):
        x = 16 + 72 * i
        S.hand_card(cv, 'Smithy' if st not in ('unplayable',) else 'Copper', x, 24, st)
        cap(name, x, 112)
    # supply states
    ps = [('afford', 'AFFORDABLE', 10), ('dear', 'TOO DEAR', 10), ('normal', 'LOW (2)', 2), ('normal', 'EMPTY', 0)]
    for i, (st, name, n) in enumerate(ps):
        x = 528 + 68 * i
        if x + 60 > 796:
            break
        S.pile(cv, 'Market', x, 24, n, st)
        cap(name, x, 112)
    # stacks
    for i, (n, name) in enumerate(((1, '1 CARD'), (4, '2 TO 5'), (40, '6 OR MORE'))):
        x = 16 + 72 * i
        S.pile(cv, 'Copper', x, 132 - 8, n)
    cap('STACKS: 1, 2 TO 5, 6 OR MORE', 16, 210 - 2)
    # backs per seat
    for i, row in enumerate(['Back'] + SEATS):
        x = 240 + 64 * i
        S.back_card(cv, x, 124, row)
    cap('BACKS: SUPPLY, SEAT 1 TO 4', 240, 208)
    # buttons in 4 states, normal and primary
    y = 232
    for i, st in enumerate(('normal', 'hover', 'pressed', 'disabled')):
        S.button(cv, 16 + 132 * i, y, 120, 20, 'END TURN', st, primary=True)
        S.button(cv, 16 + 132 * i, y + 28, 120, 20, 'CANCEL', st)
        cap(st.upper(), 16 + 132 * i, y + 52)
    # phase chips
    for i, st in enumerate(('lit', 'unlit', 'done')):
        S.chip(cv, 560 + 76 * i, y, 60, 13, 'ACTION', st)
        cap(st.upper(), 560 + 76 * i, y + 18)
    # counters, normal and changed
    for i, k in enumerate(('action', 'buy', 'coin')):
        D.put(cv, U.ALL['cnt_%s_1' % k], 560 + 40 * i, y + 34)
        D.put(cv, U.ALL['cnt_%s_2' % k], 576 + 40 * i, y + 34)
    cap('COUNTERS, NORMAL AND CHANGED', 560, y + 52)
    # plates in 4 states
    y = 300
    sts = [((), 'NORMAL'), (('current',), 'CURRENT TURN'), (('viewed',), 'VIEWED'), (('waiting',), 'WAITING FOR AN ANSWER')]
    for i, (st, name) in enumerate(sts):
        x = 16 + 200 * (i % 2) + 8
        yy = y + 60 * (i // 2)
        S.plate(cv, 2 + (i % 3), x, yy, 8, 5, 12, 3, st, think=('waiting' in st))
        cap(name, x, yy + 44)
    # badges and marks
    x0 = 440
    for i, n in enumerate((7, 2, 0, 39)):
        S.badge(cv, x0 + 30 * i + 17, 310, n)
    cap('COUNT BADGES: 7, LOW, 0, 39', x0, 328)
    for i, nm in enumerate(('lock', 'tick', 'nope', 'close', 'arrow_up', 'vp', 'coin_1', 'coin_2')):
        D.put(cv, U.ALL[nm], x0 + 16 * i, 344)
    cap('MARKS', x0, 358)
    for i, nm in enumerate(('cursor_1', 'cursor_2', 'cursor_no_1', 'cursor_no_2', 'lamp_1', 'lamp_2')):
        D.put(cv, U.ALL[nm], x0 + 18 * i, 372)
    cap('CURSOR AND LAMP', x0, 388)
    # the hint line in its three moods
    y = 430
    S.panel(cv, 16, y, 768, 60)
    for i, (s, col) in enumerate((('YOU MAY BUY CARDS', 'Text'), ('CHOOSE A CARD TO TRASH', 'Text Hi'),
                                  ('CANNOT BUY PROVINCE: IT COSTS 8, YOU HAVE 5', 'Text Warn'))):
        cv.rect(24, y + 8 + 16 * i, 5, 5, C('Ink'))
        cv.rect(25, y + 9 + 16 * i, 3, 3, C(col if col != 'Text' else 'Lit 3'))
        cv.text(s, 34, y + 7 + 16 * i, C(col))
    cap('THE HINT LINE: NORMAL, A QUESTION, CANNOT (SHOWN 2 S, THEN BACK)', 16, y + 64)
    # the cards of each frame type, side by side, for the colour check
    y = 520
    for i, k in enumerate(['Copper', 'Estate', 'Village', 'Militia', 'Moat', 'Curse']):
        D.draw_card(cv, k, 16 + 64 * i, y - 6)
    cv.image(2).save(path)
    return cv


# ==================================================================================================================== screens
def setup(cv):
    S.backdrop(cv, mats=False)
    t = 'NEW GAME'
    cv.text(t, 400 - text_width(t, 2) // 2, 12, C('Text Hi'), 2)
    # players
    S.panel(cv, 16, 40, 372, 300, 'PLAYERS')
    cv.text('OPPONENTS', 28, 62, C('Text Dim'))
    for i, n in enumerate(('1', '2', '3')):
        S.chip(cv, 104 + 40 * i, 59, 32, 13, n, 'lit' if n == '3' else 'unlit')
    rows = [(1, 'YOU', None), (2, 'RICH', 'MEDIUM'), (3, 'MARY', 'EASY'), (4, 'BRIAN', 'HARD')]
    for i, (seat, name, lvl) in enumerate(rows):
        y = 84 + 62 * i
        row = 'Seat %d' % seat
        cv.rect(24, y, 356, 54, C('Panel 4'))
        cv.rect(24, y, 4, 54, T(row, 3))
        cv.rect(36, y + 6, 42, 42, C('Ink'))
        cv.rect(37, y + 7, 40, 40, T(row, 5))
        face = U.ALL['face_' + S.PEOPLE[seat][1]]
        for j, line in enumerate(face.rows):
            for k, ch in enumerate(line):
                if ch != '.':
                    cv.put(45 + k, y + 15 + j, D.colour_of(face, ch))
        # the name field: paper with an Ink line and a caret
        cv.rect(88, y + 8, 120, 16, C('Ink'))
        cv.rect(89, y + 9, 118, 14, C('Paper'))
        cv.text(name, 94, y + 13, C('Ink'))
        if seat == 2:
            cv.rect(94 + text_width(name) + 2, y + 11, 1, 10, C('Ink'))
        if lvl:
            for k, l in enumerate(('EASY', 'MEDIUM', 'HARD')):
                S.chip(cv, 88 + 64 * k, y + 32, 60, 13, l, 'lit' if l == lvl else 'unlit')
            cv.small({'EASY': 'CAUTIOUS', 'MEDIUM': 'GREEDY', 'HARD': 'SCHEMING'}[lvl], 286, y + 12, C('Text Dim'))
            D.put(cv, U.ALL['close'], 364, y + 4)
        else:
            cv.text('HUMAN, SEAT 1', 88, y + 35, C('Text Dim'))
    # the kingdom
    S.panel(cv, 400, 40, 384, 300, 'KINGDOM')
    for i, n in enumerate(('FIRST GAME', 'MARKET DAY', 'HARD TIMES', 'RANDOM')):
        S.chip(cv, 410 + 92 * i, 59, 88, 13, n, 'lit' if i == 0 else 'unlit')
    for i, k in enumerate(S.KINGDOM):
        x = 414 + 72 * (i % 5)
        y = 86 + 100 * (i // 5)
        S.shadow(cv, x, y, 56, 80)
        D.draw_card(cv, k, x, y)
    cv.text('EVERY ACTION ONCE: A GOOD FIRST GAME', 414, 290, C('Text Dim'))
    S.button(cv, 414, 308, 150, 20, 'CARDS IN SUPPLY')
    S.button(cv, 576, 308, 112, 20, 'SHUFFLE', 'disabled')
    # pace
    S.panel(cv, 16, 352, 768, 40)
    cv.text('COMPUTER PACE', 28, 367, C('Text Dim'))
    for i, n in enumerate(('SLOW', 'NORMAL', 'FAST', 'INSTANT')):
        S.chip(cv, 120 + 64 * i, 364, 60, 13, n, 'lit' if n == 'NORMAL' else 'unlit')
    cv.text('ANIMATION', 420, 367, C('Text Dim'))
    for i, n in enumerate(('FULL', 'SHORT', 'OFF')):
        S.chip(cv, 486 + 64 * i, 364, 60, 13, n, 'lit' if n == 'FULL' else 'unlit')
    S.button(cv, 16, 420, 120, 28, 'BACK')
    S.button(cv, 584, 412, 200, 40, 'START GAME', primary=True, k=2)


def supply_pick(cv):
    plates = [(1, (5, 6, 9, 4, ('current', 'viewed', 'waiting'))), (2, (8, 4, 12, 3, ())), (3, (3, 5, 14, 0, ())), (4, (6, 5, 10, 6, ()))]
    states = {}
    for k in S.KINGDOM + list(S.FIXED):
        cost = D.CARD[k][3]
        states[k] = 'afford' if cost <= 4 else 'grey'
    states['Smithy'] = 'hover'
    PV.base_table(cv, plates, states=states)
    x, y, w, h = S.STATUS
    S.panel(cv, x, y, w, h, fill='Panel 2')
    D.put(cv, U.ALL['icon_scroll'], x + 8, y + 7)
    cv.text('WORKSHOP: GAIN A CARD COSTING UP TO', x + 20, y + 7, C('Text Hi'))
    D.put(cv, U.ALL['coin_1'], x + 20 + text_width('WORKSHOP: GAIN A CARD COSTING UP TO') + 6, y + 7)
    cv.text('4', x + 20 + text_width('WORKSHOP: GAIN A CARD COSTING UP TO') + 16, y + 7, C('Text Hi'))
    cv.text('CLICK A LIT PILE. THE CARD GOES TO YOUR DISCARD PILE.', x + 20, y + 22, C('Text'))
    S.button(cv, *S.BTN_END, label='GAIN SMITHY', primary=True)
    xi, yi, wi, hi = S.INPLAY
    S.panel(cv, xi, yi, wi, hi, 'IN PLAY')
    D.draw_card(cv, 'Workshop', S.inplay_xs(1)[0], S.INPLAY_CARDS[1])
    S.log(cv, PV.LOG_HUMAN[:4] + [(1, 'YOU PLAY WORKSHOP', None)])
    S.your_area(cv, None, 9, 4, 'Copper')
    for k, xx in zip(['Copper', 'Copper', 'Estate', 'Silver'], S.hand_xs(4)):
        S.hand_card(cv, k, xx, S.HAND_Y, 'grey')
    D.put(cv, U.ALL['cursor_1'], S.KING_X[0] + 30, S.KING_Y[1] + 40)


def option_dialog(cv):
    PV.table_human(cv)
    S.dim_all(cv)
    x, y, w, h = 200, 150, 400, 160
    D.checker(cv, x + 4, y + 4, w, h, C('Desk Dark'))
    S.panel(cv, x, y, w, h, 'END YOUR TURN?')
    cv.text('YOU HAVE 1 BUY AND', x + 20, y + 30, C('Text'))
    D.put(cv, U.ALL['coin_1'], x + 20 + text_width('YOU HAVE 1 BUY AND') + 6, y + 30)
    cv.text('5 LEFT.', x + 20 + text_width('YOU HAVE 1 BUY AND') + 16, y + 30, C('Text Hi'))
    cv.text('A DUCHY OR A MARKET IS IN REACH.', x + 20, y + 44, C('Text Dim'))
    S.button(cv, x + 20, y + 70, 172, 56, 'KEEP BUYING', 'hover', primary=True, k=2)
    S.button(cv, x + 208, y + 70, 172, 56, 'END TURN', k=2)
    cv.small('ENTER: KEEP BUYING   E: END TURN   ESC: CLOSE', x + 20, y + 138, C('Text Dim'))


def react(cv):
    PV.table_opponent(cv)
    S.dim_all(cv)
    x, y, w, h = 120, 64, 560, 300
    D.checker(cv, x + 4, y + 4, w, h, C('Desk Dark'))
    S.panel(cv, x, y, w, h, 'AN ATTACK')
    D.draw_card(cv, 'Militia', x + 16, y + 24, zoom=True)
    D.draw_card(cv, 'Moat', x + w - 16 - 128, y + 24, zoom=True)
    # the arrow from attack to reaction: a row of chevrons in Text Warn
    for i in range(5):
        cv.text('>', x + 162 + 10 * i, y + 106, C('Text Warn'))
    tx = x + 158
    cv.text('RICH PLAYS', tx + 46, y + 36, C('Text'))
    cv.text('MILITIA', tx + 50, y + 50, C('Text Warn'), 2)
    for i, s in enumerate(('EVERYONE ELSE MUST', 'DISCARD DOWN TO 3.', '', 'YOU HAVE A MOAT:', 'SHOW IT TO BE SAFE?')):
        cv.text(s, tx + 122 - text_width(s) // 2, y + 128 + 12 * i, C('Text') if i < 3 else C('Text Hi'))
    S.button(cv, x + 16, y + 240, 248, 40, 'SHOW MOAT', primary=True, k=2)
    S.button(cv, x + 296, y + 240, 248, 40, 'NO', k=2)


def discard_to_3(cv):
    plates = [(1, (5, 5, 9, 4, ('viewed', 'waiting'))), (2, (8, 4, 12, 3, ('current',))), (3, (3, 5, 14, 0, ())), (4, (6, 5, 10, 6, ()))]
    PV.base_table(cv, plates)
    S.status_bar(cv, 1, 1, 0, 0, 'RICH ATTACKS: DISCARD 2 CARDS', who='RICH', hint_col='Text Warn', auto='disabled', end='disabled')
    S.your_area(cv, None, 9, 4, 'Copper')
    S.dim_all(cv, 0, 0, S.W, 380)
    x, y, w, h = 148, 188, 644, 188
    S.panel(cv, x, y, w, h)
    D.checker(cv, x + 10, y + 10, 128, 176, C('Desk Dark'))
    D.draw_card(cv, 'Militia', x + 6, y + 6, zoom=True)
    tx = x + 148
    cv.text('RICH PLAYS MILITIA', tx, y + 10, C('Text Warn'), 2)
    cv.text('DISCARD DOWN TO 3 CARDS IN HAND.', tx, y + 34, C('Text'))
    cv.text('PICK THE 2 CARDS YOU WILL LOSE.', tx, y + 46, C('Text Dim'))
    cv.text('PICKED', tx, y + 92, C('Text Dim'))
    cv.text('1', tx + 44, y + 86, C('Text Hi'), 3)
    cv.text('OF 2', tx + 64, y + 92, C('Text Dim'))
    S.button(cv, tx, y + 148, 180, 24, 'DISCARD THESE', state='disabled', primary=True)
    cv.text('PICK 1 MORE', tx + 192, y + 157, C('Text Dim'))
    hand = [('Estate', 'selected'), ('Copper', 'normal'), ('Silver', 'normal'), ('Gold', 'normal'), ('Smithy', 'normal')]
    for (k, st), xx in zip(hand, S.hand_xs(5)):
        S.hand_card(cv, k, xx, S.HAND_Y, st)


def pile_viewer(cv):
    PV.table_human(cv)
    S.dim_all(cv)
    x, y, w, h = 80, 48, 640, 384
    D.checker(cv, x + 4, y + 4, w, h, C('Desk Dark'))
    S.panel(cv, x, y, w, h, 'THE TRASH: 12 CARDS, CHEAPEST FIRST')
    D.put(cv, U.ALL['close'], x + w - 13, y + 3)
    cards = ['Copper'] * 5 + ['Curse', 'Estate', 'Estate', 'Estate', 'Silver', 'Remodel', 'Duchy']
    for i, k in enumerate(cards):
        cx = x + 20 + 68 * (i % 9)
        cy = y + 28 + 96 * (i // 9)
        S.shadow(cv, cx, cy, 56, 80)
        D.draw_card(cv, k, cx, cy)
    # scroll arrows and a scroll bar on the right
    D.put(cv, U.ALL['arrow_up'], x + w - 16, y + 24)
    from lib import Canvas as _C
    rows = U.ALL['arrow_up'].rows[::-1]
    D.rows_put(cv, rows, x + w - 16, y + h - 40, lambda ch: C('Ink') if ch == 'A' else C('Button 1'))
    cv.rect(x + w - 14, y + 34, 3, h - 76, C('Panel 4'))
    cv.rect(x + w - 14, y + 34, 3, 60, C('Brass 3'))
    S.button(cv, x + w - 132, y + h - 34, 112, 24, 'CLOSE', primary=True)


def help_screen(cv):
    S.backdrop(cv, mats=False)
    t = 'HOW A TURN GOES'
    cv.text(t, 400 - text_width(t, 2) // 2, 12, C('Text Hi'), 2)
    cols = [('ACTION', 'cnt_action_1', ['PLAY ONE ACTION CARD', 'FROM YOUR HAND.', 'SOME CARDS GIVE YOU', 'MORE ACTIONS.']),
            ('BUY', 'cnt_buy_1', ['PLAY YOUR TREASURES,', 'THEN BUY ONE CARD', 'WITH THE COINS.', 'IT GOES TO YOUR', 'DISCARD PILE.']),
            ('CLEANUP', 'ico_discard', ['EVERYTHING YOU PLAYED', 'AND YOUR HAND GO TO', 'THE DISCARD PILE.', 'DRAW 5 NEW CARDS.'])]
    for i, (name, ic, lines) in enumerate(cols):
        x = 24 + 256 * i
        S.panel(cv, x, 40, 240, 200)
        S.chip(cv, x + 12, 52, 72, 13, name, 'lit')
        D.put(cv, U.ALL[ic], x + 214, 52)
        for j, s in enumerate(lines):
            cv.text(s, x + 12, 80 + 14 * j, C('Text'))
        if i < 2:
            cv.text('>', x + 244, 134, C('Lit 3'), 2)
    S.panel(cv, 24, 252, 752, 168, 'CONTROLS')
    keys = [('CLICK A CARD IN HAND', 'PLAY IT'), ('CLICK A PILE', 'BUY OR GAIN IT'), ('RIGHT CLICK OR HOVER', 'ZOOM ANY CARD'),
            ('CLICK A PLAYER', 'SEE THEIR AREA'), ('1 TO 9, 0', 'THE CARDS IN HAND'), ('T', 'AUTOPLAY TREASURES'),
            ('E', 'END THE PHASE'), ('ENTER', 'CONFIRM A CHOICE'), ('D', 'CARDS IN SUPPLY'), ('ESC', 'PAUSE AND MENU')]
    for i, (k, v) in enumerate(keys):
        x = 40 + 368 * (i // 5)
        y = 274 + 14 * (i % 5) * 2 // 2 + (i % 5) * 14
        cv.text(k, x, y, C('Text Hi'))
        cv.text(v, x + 150, y, C('Text'))
    cv.text('THE GAME ENDS WHEN THE PROVINCES OR ANY 3 PILES RUN OUT.', 400 - text_width('THE GAME ENDS WHEN THE PROVINCES OR ANY 3 PILES RUN OUT.') // 2, 432, C('Text Dim'))
    S.button(cv, 664, 448, 112, 24, 'BACK', primary=True)


def paused(cv):
    PV.table_human(cv)
    S.dim_all(cv)
    x, y, w, h = 280, 120, 240, 224
    D.checker(cv, x + 4, y + 4, w, h, C('Desk Dark'))
    S.panel(cv, x, y, w, h)
    t = 'PAUSED'
    cv.text(t, 400 - text_width(t, 2) // 2, y + 14, C('Text Hi'), 2)
    for i, (s, st, pr) in enumerate((('RESUME', 'hover', True), ('HELP AND RULES', 'normal', False), ('CARDS IN SUPPLY', 'normal', False),
                                     ('NEW GAME', 'normal', False), ('QUIT TO ARCADE', 'normal', False))):
        S.button(cv, x + 24, y + 44 + 34 * i, w - 48, 24, s, st, primary=pr)


def screens(path):
    jobs = [setup, supply_pick, option_dialog, react, discard_to_3, pile_viewer, help_screen, paused]
    big = Canvas(1600 + 8, 4 * 480 + 5 * 4, C('Desk Dark'))
    for i, f in enumerate(jobs):
        cv = Canvas(800, 480, C('Desk'))
        f(cv)
        ox, oy = 4 + (i % 2) * 800, 4 + (i // 2) * 484
        for y in range(480):
            big.px[oy + y][ox:ox + 800] = cv.px[y][:]
    big.image(1).save(path)
    return big


# ==================================================================================================================== effects
def effects(path):
    cv = Canvas(800, 520, C('Desk'))
    S.backdrop(cv, mats=False)

    def cap(s, x, y):
        cv.small(s, x, y, C('Text Dim'))
    # 1. the draw: the deck's top card flips (squash to 0, swap to the face, grow), 5 frames
    y = 16
    cap('1 DRAW FLIP: 5 FRAMES, 40 MS EACH, EASE OUT', 8, y)
    back = Canvas(56, 80, C('Desk'))
    D.card_back(back, 0, 0, 'Seat 1')
    face = Canvas(56, 80, C('Desk'))
    D.draw_card(face, 'Silver', 0, 0)
    for i, sq in enumerate((1.0, 0.6, 0.15, 0.6, 1.0)):
        x = 8 + 64 * i
        w = max(2, int(56 * sq))
        src = back if i < 2 else face
        if i == 2:
            cv.rect(x + 28 - w // 2, y + 10, w, 80, C('Ink'))
            continue
        for yy in range(80):
            for xx in range(w):
                c = src.px[yy][int(xx * 56 / w)]
                if c != C('Desk'):
                    cv.put(x + 28 - w // 2 + xx, y + 10 + yy, c)
    # 2. play: the slide with a trail and the landing shadow, 3 key frames
    x0 = 340
    cap('2 PLAY: 6 FRAMES, 150 MS, EASE OUT; 2 TRAIL LINES; 1 PX DIP ON LANDING', x0, y)
    for i, (dx, dy) in enumerate(((0, 0), (40, -12), (96, -16))):
        x, yy = x0 + 8 + dx * 2, y + 26 + dy
        if i == 1:
            for k in range(1, 3):
                cv.rect(x - 6 * k, yy + 10 + 20 * k, 2, 40, C('Glow Dim') if k == 1 else C('Mat Light'))
        S.shadow(cv, x, yy + (1 if i == 2 else 0), 56, 80)
        D.draw_card(cv, 'Smithy', x, yy + (1 if i == 2 else 0))
    # 3. shuffle: the discard riffles into the deck, 4 frames
    y = 124
    cap('3 SHUFFLE: 4 FRAMES, 60 MS EACH; 2 HALVES SPLIT, INTERLEAVE, SQUARE UP', 8, y)
    for i in range(4):
        x = 8 + 80 * i
        split = [8, 12, 4, 0][i]
        for k in range(4):
            off = (-split if k % 2 else split)
            lift = (3 - k) * 2 if i < 3 else 0
            D.card_back(cv, x + 8 + off, y + 8 + lift + 2 * k, 'Seat 1')
    # 4. buy: sparkle on the pile, 3 frames
    x0 = 340
    cap('4 BUY: 3 FRAMES, 70 MS EACH; A 4 POINT STAR GROWS, THEN THE CARD FLIES', x0, y)
    for i in range(3):
        x = x0 + 8 + 80 * i
        S.pile(cv, 'Silver', x, y + 16, 10, 'afford')
        cx, cy = x + 28, y + 40
        r = [3, 6, 9][i]
        for k in range(-r, r + 1):
            cv.put(cx + k, cy, C('Lit 1') if abs(k) < r - 1 else C('Lit 3'))
            cv.put(cx, cy + k, C('Lit 1') if abs(k) < r - 1 else C('Lit 3'))
        for k in range(1, r // 2 + 1):
            for sx, sy in ((1, 1), (1, -1), (-1, 1), (-1, -1)):
                cv.put(cx + sx * k, cy + sy * k, C('Lit 3'))
    # 5. trash: the card crumbles into 2 to 3 px bits that fall, 4 frames
    y = 224
    cap('5 TRASH: 4 FRAMES, 60 MS; 4 PX BLOCKS DROP OUT AND FALL; AT MOST 40 BITS', 8, y)
    rnd = random.Random(3)
    tmp = Canvas(56, 80, C('Desk'))
    D.draw_card(tmp, 'Estate', 0, 0)
    blocks = [(bx, by) for by in range(0, 80, 4) for bx in range(0, 56, 4)]
    rnd.shuffle(blocks)
    for i in range(4):
        x = 8 + 80 * i
        gone = set(blocks[:[0, 40, 140, 280][i]])
        for (bx, by) in blocks:
            if (bx, by) in gone:
                continue
            for a in range(4):
                for b in range(4):
                    cv.put(x + bx + a, y + 12 + by + b, tmp.px[by + b][bx + a])
        if i == 0:
            for k in range(10):
                cv.put(x + rnd.randint(4, 50), y + 12 + rnd.randint(4, 74), C('Danger'))
        # the fallen bits: 2 or 3 px each, at most 40 on screen
        for k, (bx, by) in enumerate(list(gone)[:40]):
            fall = [0, 3, 7, 12][i] + (k % 4)
            col = tmp.px[by + 1][bx + 1]
            cv.put(x + bx + 1, y + 12 + by + fall, col)
            cv.put(x + bx + 2, y + 12 + by + fall, col)
            if k % 2:
                cv.put(x + bx + 1, y + 12 + by + fall + 1, col)
    # 6. curse puff, 3 frames
    x0 = 340
    cap('6 CURSE ARRIVES: 3 FRAMES, 80 MS; A GREY PUFF OPENS, THE CARD IS INSIDE', x0, y)
    for i in range(3):
        x = x0 + 8 + 80 * i
        if i == 2:
            D.draw_card(cv, 'Curse', x, y + 12)
        r = [8, 18, 26][i]
        cx, cy = x + 28, y + 52
        for a in range(0, 360, 30):
            import math
            px = cx + int(r * math.cos(math.radians(a + i * 10)))
            py = cy + int(r * math.sin(math.radians(a + i * 10)))
            for dx in range(-2, 3):
                for dy in range(-2, 3):
                    if dx * dx + dy * dy <= 4 and (i < 2 or (dx + dy) % 2 == 0):
                        cv.put(px + dx, py + dy, C('Pic Stone') if (dx + dy) % 2 else C('Pic Stone Light'))
    # 7. pile runs out: 2 frames
    y = 328
    cap('7 PILE OUT: WHITE 80 MS, EMPTY + RING 400 MS', 8, y)
    x = 16
    cv.rect(x, y + 12, 56, 80, C('Ink'))
    cv.rect(x + 1, y + 13, 54, 78, C('Paper Light'))
    S.pile(cv, 'Market', x + 80, y + 12, 0)
    S.ring(cv, x + 80, y + 12, 56, 80, C('Danger'), 1)
    # 8. new turn banner, 3 frames
    x0 = 200
    cap('8 NEW TURN BANNER: SWIPES IN 120 MS, HOLDS 500 MS, OUT 120 MS', x0, y)
    for i, cut in enumerate((0.35, 1.0, 1.0)):
        by = y + 14 + 26 * i
        w = int(360 * cut)
        cv.rect(x0, by, w, 20, C('Ink'))
        cv.rect(x0 + 1, by + 1, w - 2, 18, T('Seat 2', 3))
        cv.rect(x0 + 1, by + 1, w - 2, 1, T('Seat 2', 2))
        if cut == 1.0:
            s = "RICH, TURN 6" if i == 1 else "YOUR TURN"
            cv.text(s, x0 + 180 - text_width(s, 2) // 2, by + 3, C('Paper'), 2)
            if i == 2:
                cv.rect(x0 + 1, by + 1, w - 2, 18, T('Seat 1', 3))
                cv.text(s, x0 + 180 - text_width(s, 2) // 2, by + 3, C('Paper'), 2)
    # 9. cannot: the shake offsets and the flash
    y = 424
    cap('9 CANNOT: SHAKE X +2, -2, +1, -1, 0 AT 40 MS; DANGER RING 300 MS; HINT LINE REASON 2 S', 8, y)
    for i, dx in enumerate((2, -2, 1, -1, 0)):
        x = 16 + 72 * i + dx
        D.draw_card(cv, 'Province', x, y + 12, dim=(i < 4))
        S.ring(cv, x, y + 12, 56, 80, C('Danger'), 1)
    # 10. coin roll
    x0 = 400
    cap('10 COIN ROLL: THE DIGIT SLIDES UP 7 PX IN 3 FRAMES (40 MS EACH)', x0, y)
    for i in range(4):
        x = x0 + 40 * i
        cv.rect(x, y + 14, 30, 22, C('Panel 3'))
        off = [0, 3, 5, 7][i] * 2
        for k, d in enumerate(('2', '5')):
            yy = y + 18 - off + 14 * k
            if y + 14 <= yy and yy + 14 <= y + 36:
                cv.text(d, x + 9, yy, C('Text Hi'), 2)
            elif yy < y + 36 and yy + 14 > y + 14:
                tmp = Canvas(12, 14, C('Panel 3'))
                tmp.text(d, 0, 0, C('Text Hi'), 2)
                for j in range(14):
                    if y + 14 <= yy + j < y + 36:
                        for xx in range(12):
                            if tmp.px[j][xx] != C('Panel 3'):
                                cv.put(x + 9 + xx, yy + j, tmp.px[j][xx])
    cv.image(2).save(path)
    return cv


# ==================================================================================================================== sheets
def sprite_sheet(path):
    items = list(U.ALL.values())
    cols = 10
    cw, ch = 32, 34
    rows = (len(items) + cols - 1) // cols
    cv = Canvas(max(cols * cw + 8, 6 + 60 * 7), rows * ch + 8 + 90, C('Desk'))
    for i, s in enumerate(items):
        x = 6 + (i % cols) * cw
        y = 6 + (i // cols) * ch
        if (i // cols) % 2:
            cv.rect(x - 2, y - 2, cw - 2, ch - 2, C('Paper'))
        D.put(cv, s, x, y)
    # the frames of each type and the backs, table size
    y0 = 8 + rows * ch
    for i, t in enumerate(D.F.TYPES):
        D.rows_put(cv, D.frame_rows(t, False), 6 + 60 * i, y0, D.frame_cmap(t))
    D.card_back(cv, 6 + 60 * 6, y0 + 0, 'Back') if 6 + 60 * 6 + 56 < cv.w else None
    cv.image(4).save(path)
    return cv


def picture_sheet(path):
    import pictures as P
    from palette import hx
    from pic import PIC_HEX
    n = len(P.CARDS)
    cv = Canvas(6 * 120 + 8, 3 * (72 + 36 + 14) + 8, C('Desk'))
    for i, c in enumerate(P.CARDS):
        x = 8 + (i % 6) * 120
        y = 8 + (i // 6) * 122
        D.rows_put(cv, D.pic_rows(c[0], True), x, y, lambda ch: hx(PIC_HEX[ch]))
        D.rows_put(cv, D.pic_rows(c[0], False), x, y + 76, lambda ch: hx(PIC_HEX[ch]))
        cv.small(c[1], x + 52, y + 80, C('Text Dim'))
    cv.image(3).save(path)
    return cv


if __name__ == '__main__':
    import sys
    out = sys.argv[1]
    states(os.path.join(out, 'dominion-states.png'))
    screens(os.path.join(out, 'dominion-screens.png'))
    effects(os.path.join(out, 'dominion-effects.png'))
    sprite_sheet(os.path.join(out, 'dominion-sprites.png'))
    picture_sheet(os.path.join(out, 'dominion-pictures.png'))
