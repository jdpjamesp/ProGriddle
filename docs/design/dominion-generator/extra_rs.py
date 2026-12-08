"""The Rising Sun sheets: the setup screen, the other screens and dialogs, the effect frames, and the sheets of new pictures and
frames. Every number here is the one the design file gives (section 14)."""
import os
import random
from lib import Canvas, text_width
from palette import C, T, hx
import draw as D
import draw_rs as DR
import scene as S
import scene_rs as SR
import ui as U
import ui_rs as R
import preview as PV
import preview_rs as PR
import extra as X

VARIANT_CHIPS = [('CLASSIC', 414, 59, 88), ('RISING SUN', 506, 59, 96)]
RS_KINGDOMS = ['HEADING EAST', 'DAWN OF AN ERA', 'SPRING FORWARD', 'MONEY TO BURN', 'RANDOM', 'RANDOM MIXED']
RS_KINGDOM_CHIPS = [(414 + 122 * (i % 3), 76 + 15 * (i // 3), 118, 13) for i in range(6)]
SETUP_CARDS = (414, 110, 72, 84)        # first card, x pitch, y pitch: 2 rows of 5 table cards
SETUP_LAND = [(414, 276), (526, 276), (638, 276)]   # up to two Events then the Prophecy, table size landscape
SETUP_NOTE_Y = 400
SETUP_BTN_SUPPLY = (152, 420, 150, 24)
SETUP_BTN_SHUFFLE = (310, 420, 112, 24)
SEAL = 32                               # the RISING SUN seal, 32 x 32


def icon_tile(cv, name, x, y):
    """A type icon on a dark ground sits on a 9 x 9 tile: Ink rim, Paper inside, the icon over it (its Ink lines then read)."""
    cv.rect(x, y, 9, 9, C('Ink'))
    cv.rect(x + 1, y + 1, 7, 7, C('Paper'))
    DR.put(cv, DR.sprite(name), x + 1, y + 1)


def seal(cv, x, y, k=1):
    """The RISING SUN seal: a square stamp in the Omen row, a 1 px Paper keyline inside, the sun icon over two words in 3 x 5.
    At k = 2 every pixel is doubled (title screen)."""
    tmp = Canvas(SEAL, SEAL, None)
    tmp.rect(0, 0, SEAL, SEAL, C('Ink'))
    tmp.rect(1, 1, SEAL - 2, SEAL - 2, T('Omen', 4))
    tmp.rect(3, 3, SEAL - 6, 1, C('Paper'))
    tmp.rect(3, SEAL - 4, SEAL - 6, 1, C('Paper'))
    tmp.rect(3, 3, 1, SEAL - 6, C('Paper'))
    tmp.rect(SEAL - 4, 3, 1, SEAL - 6, C('Paper'))
    icon_tile(tmp, 'icon_sun', 11, 5)
    tmp.small('RISING', 5, 16, C('Paper'))
    tmp.small('SUN', 10, 22, C('Paper'))
    for j in range(SEAL):
        for i in range(SEAL):
            c = tmp.px[j][i]
            if c is not None:
                cv.rect(x + i * k, y + j * k, k, k, c)


# ==================================================================================================================== screens
def setup_rs(cv):
    """The setup screen with Rising Sun chosen: the players and pace panels as before; the kingdom panel gets the variant chips,
    six kingdom chips in two rows, the ten cards, and the Events and Prophecy as table size landscape cards. The two kingdom
    buttons move to the bottom row, between BACK and START GAME."""
    X.setup(cv)
    # clear the kingdom panel and draw it again
    S.panel(cv, 400, 40, 384, 300, 'KINGDOM')
    cv.rect(140, 404, 440, 48, C('Desk'))
    for name, x, y, w in VARIANT_CHIPS:
        S.chip(cv, x, y, w, 13, name, 'lit' if name == 'RISING SUN' else 'unlit')
    cv.small('THE EASTERN CARDS', 610, 63, C('Text Dim'))
    for (x, y, w, h), n in zip(RS_KINGDOM_CHIPS, RS_KINGDOMS):
        S.chip(cv, x, y, w, h, n, 'lit' if n == 'HEADING EAST' else 'unlit')
    x0, y0, px, py = SETUP_CARDS
    for i, k in enumerate(PR.KINGDOM):
        x, y = x0 + px * (i % 5), y0 + py * (i // 5)
        S.shadow(cv, x, y, 56, 80)
        D.draw_card(cv, k, x, y)
    for (x, y), k in zip(SETUP_LAND, ['Gather', 'Continue', 'GoodHarvest']):
        S.shadow(cv, x, y, 108, 60)
        D.draw_card(cv, k, x, y)
    note = 'HEADING EAST: A GENTLE FIRST GAME WITH 2 EVENTS AND A PROPHECY (8 SUNS)'
    cv.small(note, 152, SETUP_NOTE_Y + 6, C('Text Dim'))
    S.button(cv, *SETUP_BTN_SUPPLY, label='CARDS IN SUPPLY')
    S.button(cv, *SETUP_BTN_SHUFFLE, label='SHUFFLE', state='disabled')


def details_rs(cv, tab='events'):
    """Cards in Supply, Rising Sun: two tabs under the title. KINGDOM is the classic page (ten zoom cards). EVENTS AND PROPHECY
    shows them as landscape zoom cards, which hold the whole rule (up to 9 lines of 20)."""
    S.backdrop(cv, mats=False)
    title = 'CARDS IN SUPPLY'
    cv.text(title, (S.W - text_width(title, 2)) // 2, 6, C('Text Hi'), 2)
    S.chip(cv, 400 - 4 - 120, 24, 120, 13, 'KINGDOM (10)', 'lit' if tab == 'kingdom' else 'unlit')
    S.chip(cv, 404, 24, 176, 13, 'EVENTS AND PROPHECY (3)', 'lit' if tab == 'events' else 'unlit')
    if tab == 'kingdom':
        for i, k in enumerate(PR.KINGDOM):
            x = 48 + 144 * (i % 5)
            y = 44 + 188 * (i // 5)
            D.checker(cv, x + 4, y + 4, 128, 176, C('Desk Dark'))
            D.draw_card(cv, k, x, y, zoom=True)
    else:
        for x, k in ((128, 'Gather'), (416, 'Continue')):
            D.checker(cv, x + 4, 48 + 4, 256, 136, C('Desk Dark'))
            D.draw_card(cv, k, x, 48, zoom=True)
        D.checker(cv, 272 + 4, 208 + 4, 256, 136, C('Desk Dark'))
        D.draw_card(cv, 'GoodHarvest', 272, 208, zoom=True, suns=(8, 8))
        icon_tile(cv, 'icon_ticket', 126, 191)
        cv.small('EVENTS: BUY ONE WITH A BUY AND ITS COST. IT DOES ITS THING AT ONCE AND NEVER JOINS YOUR DECK.', 138, 193,
                 C('Text Dim'))
        icon_tile(cv, 'icon_eye', 126, 351)
        for i, s in enumerate(('THE PROPHECY SLEEPS UNTIL THE LAST SUN IS TAKEN (OMEN CARDS TAKE THEM), THEN IT IS IN FORCE',
                               'FOR EVERYONE TO THE END OF THE GAME.')):
            cv.small(s, 138, 353 + 8 * i, C('Text Dim'))
    S.button(cv, 48, 424, 160, 24, 'SHOW BASIC CARDS')
    S.button(cv, 632, 424, 120, 24, 'BACK', primary=True)


def kitsune(cv):
    """Kitsune: choose two of four. Four toggle tiles in a 2 x 2 grid; a chosen tile is lit with a tick; once two are chosen the
    others grey out and DO THESE lights."""
    PR.table_rs(cv)
    S.dim_all(cv)
    x, y, w, h = 120, 64, 560, 300
    D.checker(cv, x + 4, y + 4, w, h, C('Desk Dark'))
    S.panel(cv, x, y, w, h, 'KITSUNE: CHOOSE TWO')
    D.draw_card(cv, 'Kitsune', x + 16, y + 24, zoom=True)
    tx = x + 160
    opts = [('+1 ACTION', 'cnt_action_1', 'chosen'), ('+2 COINS', 'coin_1', 'chosen'), ('OTHERS GAIN A CURSE', None, 'grey'),
            ('GAIN A SILVER', None, 'grey')]
    for i, (s, ic, st) in enumerate(opts):
        bx, by = tx + 196 * (i % 2), y + 40 + 56 * (i // 2)
        bw, bh = 184, 44
        if st == 'chosen':
            cv.rect(bx, by, bw, bh, C('Ink'))
            cv.rect(bx + 1, by + 1, bw - 2, bh - 2, C('Lit 3'))
            cv.rect(bx + 1, by + 1, bw - 2, 1, C('Lit 1'))
            cv.rect(bx + 1, by + bh - 2, bw - 2, 1, C('Lit 4'))
            fg = C('Ink')
        else:
            cv.rect(bx, by, bw, bh, C('Ink'))
            cv.rect(bx + 1, by + 1, bw - 2, bh - 2, C('Panel 4'))
            fg = C('Text Dim')
        # the tick box
        cv.rect(bx + 8, by + 15, 13, 13, C('Ink'))
        cv.rect(bx + 9, by + 16, 11, 11, C('Paper') if st == 'chosen' else C('Panel 2'))
        if st == 'chosen':
            for k2, (a, b) in enumerate(((0, 5), (1, 6), (2, 7), (3, 6), (4, 5), (5, 4), (6, 3), (7, 2))):
                cv.rect(bx + 11 + a, by + 16 + b, 1, 2, C('Ink'))
        cv.text(s, bx + 28, by + 18, fg)
        if ic:
            D.put(cv, U.ALL[ic], bx + bw - 18, by + 16, dim=(st != 'chosen'))
    cv.text('CHOSEN', tx, y + 168, C('Text Dim'))
    cv.text('2', tx + 44, y + 162, C('Text Hi'), 3)
    cv.text('OF 2', tx + 64, y + 168, C('Text Dim'))
    cv.small('CLICK A LIT TILE AGAIN TO UNCHOOSE IT. KEYS 1 TO 4.', tx, y + 190, C('Text Dim'))
    S.button(cv, tx, y + 240, 184, 40, 'DO THESE', 'hover', primary=True, k=2)
    S.button(cv, tx + 196, y + 240, 184, 40, 'CLEAR', k=2)


def sickness(cv):
    """Sickness, at the start of your turn: the Prophecy's zoom on the left (awake), its two choices as big buttons with what each
    costs drawn above them: a Curse going onto your deck, or three cards leaving your hand."""
    PR.table_rs(cv)
    S.dim_all(cv)
    x, y, w, h = 64, 96, 672, 248
    D.checker(cv, x + 4, y + 4, w, h, C('Desk Dark'))
    S.panel(cv, x, y, w, h, 'SICKNESS: YOUR TURN STARTS')
    D.draw_card(cv, 'Sickness', x + 12, y + 24, zoom=True, awake=True)
    tx = x + 284
    cv.text('CHOOSE ONE', tx, y + 28, C('Text Hi'), 2)
    # left: the Curse lands on the deck
    S.stack_of_backs(cv, tx + 16, y + 74, 8, 'Seat 1', '')
    D.draw_card(cv, 'Curse', tx + 80, y + 66)
    cv.text('>', tx + 72 - 4, y + 104, C('Text Warn'))
    # right: three cards to the discard
    for i in range(3):
        D.draw_card(cv, ['Copper', 'Estate', 'Copper'][i], tx + 196 + 18 * i, y + 66 + 2 * i)
    S.button(cv, tx, y + 168, 180, 56, 'CURSE ON DECK', 'hover', primary=True, k=2)
    S.button(cv, tx + 196, y + 168, 180, 56, 'DISCARD 3', k=2)
    cv.small('GAIN A CURSE ONTO YOUR DECK', tx + 4, y + 230, C('Text Dim'))
    cv.small('THEN PICK 3 CARDS FROM YOUR HAND', tx + 200, y + 230, C('Text Dim'))
    cv.small('KEYS 1: CURSE   2: DISCARD', x + 12, y + 176, C('Text Dim'))


def kind_emperor(cv):
    """Kind Emperor in force, start of your turn: the ask lives in the status bar (sun icon, Omen 2 hint text) and the Action piles
    are lit; the rest grey out. No dialog: you click a pile."""
    plates = [(1, (5, 5, 9, 4, ('current', 'viewed')), 0), (2, (8, 5, 12, 3, ()), 0), (3, (3, 5, 14, 0, ()), 0),
              (4, (6, 5, 10, 6, ()), 0)]
    S.backdrop(cv)
    states = {k: ('afford' if 'Action' in DR.RS_CARD[k][2] else 'grey') for k in PR.KINGDOM}
    for k in S.FIXED:
        states[k] = 'grey'
    states['Samurai'] = 'hover'
    SR.supply_rs(cv, PR.KINGDOM, PR.COUNTS, states=states)
    PR.plates_rs(cv, plates)
    PR.trash(cv)
    x, y, w, h = S.STATUS
    S.panel(cv, x, y, w, h, fill='Panel 2')
    icon_tile(cv, 'icon_sun', x + 7, y + 6)
    s = 'KIND EMPEROR: GAIN AN ACTION CARD INTO YOUR HAND'
    cv.text(s, x + 20, y + 7, T('Omen', 2))
    cv.text('CLICK A LIT PILE. IT GOES STRAIGHT TO YOUR HAND.', x + 20, y + 22, C('Text'))
    S.button(cv, *S.BTN_END, label='GAIN SAMURAI', primary=True)
    SR.in_play_rs(cv, [], [])
    SR.rs_panel(cv, 'KindEmperor', (0, 5), True, ['Gather'], [(1, 'YOUR TURN 12', 'turn')])
    S.your_area(cv, None, 9, 4, 'Copper')
    for k, xx in zip(['Copper', 'Silver', 'Estate', 'Copper', 'Poet'], S.hand_xs(5)):
        S.hand_card(cv, k, xx, S.HAND_Y, 'grey')
    D.put(cv, U.ALL['cursor_1'], S.KING_X[4] + 30, S.KING_Y[1] + 40)


def title_rs(cv):
    """The title screen once Rising Sun is the chosen variant: unchanged, plus the seal at 2x pressed onto the ribbon's right end,
    as a printer's mark."""
    PV.title(cv)
    t = PV.TITLE()
    tw = text_width(t, 3)
    rx = 400 - tw // 2 - 28
    seal(cv, rx + tw + 56 + 16, 84 - 14, 2)


def end_rs(cv):
    """The end screen of a Rising Sun game: the sub line also says when the Sun rose, and the Prophecy in force is named in the
    panel's foot with its icon. Debt left unpaid (Mary's 3 here) is shown greyed under the name (it does not change the score)."""
    PV.end_screen(cv)
    x, y, w, h = 120, 40, 560, 400
    cv.rect(x + 8, y + 30, w - 16, 10, C('Panel 3'))
    sub = 'THE PROVINCES RAN OUT ON TURN 18. THE SUN ROSE ON TURN 11.'
    cv.text(sub, 400 - text_width(sub) // 2, y + 32, C('Text Dim'))
    seal(cv, x + w - 40, y + 6)
    # the third row ended owing 3: the diamond and the number under his name
    ry = y + 70 + 2 * 72
    DR.put(cv, R.RS['debt_9'], x + 150, ry + 36)
    cv.text('3', x + 161, ry + 36, C('Text Dim'))
    cv.small('UNPAID', x + 172, ry + 38, C('Text Dim'))
    s = 'HARSH WINTER WAS IN FORCE'
    lx = 400 - (len(s) * 4 + 11) // 2
    icon_tile(cv, 'icon_sun', lx, y + 353)
    cv.small(s, lx + 12, y + 355, T('Omen', 2))


def screens_rs(path):
    jobs = [setup_rs, lambda cv: details_rs(cv, 'events'), kitsune, sickness, kind_emperor, title_rs, end_rs,
            lambda cv: details_rs(cv, 'kingdom')]
    big = Canvas(1600 + 8, 4 * 480 + 5 * 4, C('Desk Dark'))
    shots = []
    for i, f in enumerate(jobs):
        cv = Canvas(800, 480, C('Desk'))
        f(cv)
        shots.append(cv)
        ox, oy = 4 + (i % 2) * 800, 4 + (i // 2) * 484
        for y in range(480):
            big.px[oy + y][ox:ox + 800] = cv.px[y][:]
    big.image(1).save(path)
    return shots


# ==================================================================================================================== effects
def squash(cv, src, x, y, w, h, sq, key):
    nw = max(1, int(w * sq))
    for yy in range(h):
        for xx in range(nw):
            c = src.px[yy][int(xx * w / nw)]
            if c != key:
                cv.put(x + w // 2 - nw // 2 + xx, y + yy, c)


def dither(cv, x, y, w, h, c, step):
    """Fade by an ordered 2 x 2 dither: step 1 covers 1 of 4 pixels, 2 covers 2, 3 covers 3."""
    order = [(0, 0), (1, 1), (1, 0), (0, 1)]
    for j in range(h):
        for i in range(w):
            if (i % 2, j % 2) in order[:step]:
                cv.put(x + i, y + j, c)


def effects_rs(path):
    cv = Canvas(800, 520, C('Desk'))
    S.backdrop(cv, mats=False)
    key = (1, 2, 3)

    def cap(s, x, y):
        cv.small(s, x, y, C('Text Dim'))

    def strip_at(x, y, left, of, awake=False):
        sub = Canvas(800, 480, key)
        old = SR.PROPHECY_STRIP
        SR.PROPHECY_STRIP = (0, 4, 216, 30)
        SR.prophecy_strip(sub, 'HarshWinter', left, of, awake)
        SR.PROPHECY_STRIP = old
        for j in range(36):
            for i in range(216):
                c = sub.px[j][i]
                if c != key:
                    cv.put(x + i, y + j - 4, c)

    # 1. a Sun leaves: the token lifts 3 px a frame, fades by dither, and the spent tile shows; the count ticks
    y = 12
    cap('1 A SUN LEAVES: 4 FRAMES, 60 MS EACH. THE TILE LIFTS 2 PX A FRAME AND FADES BY DITHER, THE COUNT TICKS ON THE LAST', 8, y)
    for f in range(4):
        x = 8 + 228 * f if f < 3 else 692
        if f < 3:
            strip_at(x, y + 12, 4 if f == 0 else 3, 8)
            if f:
                tx, ty = x + 6 + 11 * 3, y + 12 + 12 - 2 * f
                cv.rect(tx, ty, 9, 11, C('Paper'))
                DR.put(cv, DR.sprite('sun_1'), tx, ty, 'Omen')
                dither(cv, tx, ty, 9, 9, C('Paper'), f)
        else:
            pip = R.RS['sun_pip']
            tmp = Canvas(len(pip.rows[0]), len(pip.rows), None)
            DR.put(tmp, pip, 0, 0, 'Omen')
            for j in range(tmp.h):
                for i in range(tmp.w):
                    if tmp.px[j][i] is not None:
                        cv.rect(x + 3 * i, y + 14 + 3 * j, 3, 3, tmp.px[j][i])
            cap('THE PIP (3X) FLIES TO', x + 20, y + 16)
            cap('THE TAKER\'S PLATE', x + 20, y + 24)
    # 2. the Prophecy wakes
    y = 64
    cap('2 THE PROPHECY WAKES: 6 FRAMES. RAYS GROW (2 FRAMES), THE STRIP TURNS TO THE OMEN ROW, THE BANNER DROPS AND HOLDS 1.5 S', 8, y)
    strip_at(8, y + 12, 0, 8)
    for i in range(0, 216, 8):
        cv.put(8 + i + 4, y + 12 + 3, T('Omen', 2))
    strip_at(236, y + 12, 0, 8, True)
    # the banner, as it holds over the table centre
    bx, by, bw, bh = 464, y + 10, 328, 34
    cv.rect(bx, by, bw, bh, C('Ink'))
    cv.rect(bx + 1, by + 1, bw - 2, bh - 2, T('Omen', 4))
    cv.rect(bx + 1, by + 1, bw - 2, 1, T('Omen', 3))
    cv.rect(bx + 3, by + 3, bw - 6, bh - 6, T('Omen', 5))
    icon_tile(cv, 'icon_sun', bx + 7, by + 5)
    cv.text('THE SUN HAS RISEN', bx + 20, by + 6, T('Omen', 1))
    cv.small('HARSH WINTER IS NOW IN FORCE FOR EVERYONE', bx + 20, by + 20, C('Paper'))
    for i in range(7):
        cv.rect(bx + 24 + 44 * i, by - 4, 2, 3, T('Omen', 2))
    # 3. Debt lands and is paid
    y = 122
    cap('3 DEBT LANDS: THE DIAMOND DROPS 12 PX IN 4 FRAMES (40 MS), 1 PX BOUNCE, THE NUMBER TICKS UP ONE A FRAME', 8, y)
    for f, (dy, n) in enumerate(((-12, 0), (-6, 1), (1, 2), (0, 3))):
        x = 8 + 64 * f
        cv.rect(x, y + 30, 56, 18, C('Panel 2'))
        DR.put(cv, R.RS['cnt_debt_%d' % (2 if f == 3 else 1)], x + 4, y + 32 + dy)
        cv.text(str(n), x + 20, y + 32, C('Text Warn'), 2)
    x0 = 300
    cap('PAYING: A COIN FLIES INTO THE DIAMOND PER POINT (80 MS), BOTH NUMBERS TICK DOWN, THE DIAMOND DIMS AT 0', x0, y + 8)
    for f, (coins, debt) in enumerate(((5, 3), (4, 2), (3, 1), (2, 0))):
        x = x0 + 120 * f
        cv.rect(x, y + 30, 112, 18, C('Panel 2'))
        D.put(cv, U.ALL['coin_1'], x + 4, y + 33)
        cv.text(str(coins), x + 16, y + 32, C('Text Hi'), 2)
        DR.put(cv, R.RS['cnt_debt_1'], x + 60, y + 32)
        cv.text(str(debt), x + 76, y + 32, C('Text Warn') if debt else C('Text Dim'), 2)
        if debt == 0:
            dither(cv, x + 60, y + 32, 13, 13, C('Panel 2'), 2)
        if f < 3:
            D.put(cv, U.ALL['coin_1'], x + 40, y + 24 - 2 * f)
    # 4. a Shadow card leaps from the deck
    y = 182
    cap('4 A SHADOW CARD LEAPS: THE SHADOW BACK RISES OUT OF THE DECK (3 FRAMES), FLIPS (SQUASH, 3 FRAMES), LANDS IN THE IN DECK FRAME', 8, y)
    back = Canvas(56, 80, key)
    D.rows_put(back, D.F.card_back_shadow(D.F.TABLE), 0, 0, D.frame_cmap('Seat 1'))
    face = Canvas(56, 80, key)
    D.draw_card(face, 'Alley', 0, 0)
    S.stack_of_backs(cv, 8, y + 34, 6, 'Seat 1', '')
    for f, (dx, dy, sq, src) in enumerate(((60, -10, 1.0, back), (120, -16, 0.5, back), (180, -16, 0.5, face), (240, -8, 1.0, face))):
        squash(cv, src, 8 + dx + 20, y + 34 + dy, 56, 80, sq, key)
    for i in range(3):
        cv.rect(80 + 12 * i, y + 120, 6, 1, T('Shadow', 2))
    # 5. Divine Wind sweeps the kingdom
    y = 316
    cap('5 DIVINE WIND: A BAND OF WIND LINES CROSSES THE KINGDOM LEFT TO RIGHT (8 FRAMES), PILES FADE UNDER IT, NEW PILES DEAL IN', 8, y)
    olds = ['Alley', 'Poet', 'Ninja']
    news = ['Ronin', 'Rice', 'Tanuki']
    for f in range(4):
        x0 = 8 + 196 * f
        sweep = [-20, 70, 150, 220][f]
        for i in range(3):
            px = x0 + 62 * i
            k = news[i] if f == 3 else olds[i]
            if f == 3 or px + 28 > x0 + sweep + 30:
                S.pile(cv, k, px, y + 14, 10)
            else:
                S.pile(cv, k, px, y + 14, 10)
                dither(cv, px, y + 14, 58, 84, C('Mat'), 3 if px + 56 < x0 + sweep else 2)
        if 0 <= sweep <= 190:
            rnd = random.Random(f)
            for j in range(10):
                ly = y + 18 + 8 * j
                lx = x0 + sweep - rnd.randint(0, 16)
                cv.rect(lx, ly, rnd.randint(10, 24), 1, T('Prophecy', 1))
                cv.rect(lx - 6, ly + 1, 6, 1, T('Prophecy', 2))
    # 6. an Event is bought
    y = 424
    cap('6 AN EVENT IS BOUGHT: HOVER, PRESS (1 PX DOWN), A PUNCH HOLE IN THE TICKET, A DOTTED GHOST OUTLINE RISES 12 PX AND FADES, BUYS TICK', 8, y)
    for f in range(4):
        x = 8 + 128 * f
        yy = y + 30 + (1 if f == 1 else 0)
        D.draw_card(cv, 'Gather', x, yy)
        if f == 0:
            S.ring(cv, x, yy, 108, 60, C('Hover'), 1)
        if f >= 2:
            cv.rect(x + 98, yy + 4, 4, 4, C('Ink'))
            cv.rect(x + 99, yy + 5, 2, 2, C('Mat'))
            # the ghost: the card's outline in Paper, dotted, rising
            gy = yy - (6 if f == 2 else 12)
            step = 2 if f == 2 else 4
            for i in range(0, 108, step):
                cv.put(x + i, gy, C('Paper'))
                cv.put(x + i, gy + 59, C('Paper')) if gy + 59 < yy else None
            for j in range(0, 60, step):
                if gy + j < yy:
                    cv.put(x, gy + j, C('Paper'))
                    cv.put(x + 107, gy + j, C('Paper'))
    for f, b in enumerate((1, 1, 0)):
        cx = 540 + 84 * f
        cv.rect(cx, y + 40, 76, 20, C('Panel 2'))
        D.put(cv, U.ALL['cnt_buy_%d' % (2 if f == 2 else 1)], cx + 4, y + 43)
        cv.text(str(b), cx + 20, y + 42, C('Text Hi'), 2)
        cv.text('BUYS' if b != 1 else 'BUY', cx + 34, y + 49, C('Text Dim'))
    cv.image(2).save(path)
    return cv


# ==================================================================================================================== sheets
def picture_sheet_rs(path):
    import pictures as P
    from pic import PIC_HEX
    items = P.RISING
    n = len(items)
    cv = Canvas(6 * 120 + 8, (n + 5) // 6 * 122 + 8, C('Desk'))
    for i, c in enumerate(items):
        x = 8 + (i % 6) * 120
        y = 8 + (i // 6) * 122
        D.rows_put(cv, D.pic_rows(c[0], True), x, y, lambda ch: hx(PIC_HEX[ch]))
        D.rows_put(cv, D.pic_rows(c[0], False), x, y + 76, lambda ch: hx(PIC_HEX[ch]))
        cv.small(DR.SHORT.get(c[0], c[1])[:15], x + 52, y + 80, C('Text Dim'))
        cv.small(c[2][0].upper()[:8], x + 52, y + 88, T(c[2][0] if c[2][0] in ('Event', 'Prophecy') else 'Action', 2)
                 if c[2][0] in ('Event', 'Prophecy') else C('Text Dim'))
    cv.image(3).save(path)
    return cv


def frames_sheet(path):
    """Every new frame: the four portrait types at table size and zoom (with a card in each), the two landscape types at both sizes
    (the Prophecy asleep and awake), the multi-type cards, the Shadow back in all five rows at both sizes, and the new sprites."""
    cv = Canvas(1040, 760, C('Desk'))
    S.backdrop(cv, mats=False)

    def cap(s, x, y):
        cv.small(s, x, y, C('Text Dim'))
    # row 1: bare table frames of the six new types, then cards that use them
    cap('BARE FRAMES, TABLE SIZE: DURATION, SHADOW, OMEN, COMMAND', 8, 6)
    for i, t in enumerate(('Duration', 'Shadow', 'Omen', 'Command')):
        D.rows_put(cv, DR.frame_rows(t, 'table'), 8 + 62 * i, 16, D.frame_cmap(t))
    cap('CARDS: ONE AND MORE TYPES (PRECEDENCE PICKS THE FRAME)', 264, 6)
    ks = ['Riverboat', 'Samurai', 'Alley', 'Ninja', 'TeaHouse', 'Kitsune', 'Daimyo', 'Rice', 'Artist', 'Harbinger', 'Merchant']
    for i, k in enumerate(ks):
        D.draw_card(cv, k, 264 + 62 * i, 16)
    # row 2: zoom cards
    cap('ZOOM: THE THREE TYPE LINE DROPS ACTION, ICONS SHOW EVERY TYPE', 8, 104)
    for i, k in enumerate(['Samurai', 'Ninja', 'Kitsune', 'Daimyo', 'Fishmonger', 'Rice', 'Artist']):
        D.checker(cv, 8 + 136 * i + 4, 114 + 4, 128, 176, C('Desk Dark'))
        D.draw_card(cv, k, 8 + 136 * i, 114, zoom=True)
    # row 3: landscape
    y = 300
    cap('LANDSCAPE, TABLE SIZE 108 X 60', 8, y)
    for i, (k, kw) in enumerate((('Continue', {}), ('Credit', {}), ('GoodHarvest', {}), ('GoodHarvest', {'awake': True}))):
        D.draw_card(cv, k, 8 + 116 * (i % 2), y + 10 + 66 * (i // 2), **kw)
    cap('LANDSCAPE ZOOM 256 X 136: EVENT, PROPHECY ASLEEP, PROPHECY AWAKE (THE LONGEST RULE, 9 LINES)', 248, y)
    D.draw_card(cv, 'ReceiveTribute', 248, y + 10, zoom=True)
    D.draw_card(cv, 'Enlightenment', 512, y + 10, zoom=True, suns=(3, 8))
    D.draw_card(cv, 'Enlightenment', 776, y + 10, zoom=True, awake=True)
    # row 4: the Shadow backs
    y = 456
    cap('THE SHADOW BACK: BACK, SEAT 1 TO 4, TABLE AND ZOOM; WITH THE NORMAL BACK FOR COMPARISON', 8, y)
    for i, row in enumerate(('Back', 'Seat 1', 'Seat 2', 'Seat 3', 'Seat 4')):
        D.rows_put(cv, D.F.card_back_shadow(D.F.TABLE), 8 + 62 * i, y + 10, D.frame_cmap(row))
        cap(row.upper(), 8 + 62 * i, y + 94)
    D.card_back(cv, 8 + 62 * 5, y + 10, 'Seat 1')
    cap('NORMAL', 8 + 62 * 5, y + 94)
    D.rows_put(cv, D.F.card_back_shadow(D.F.ZOOM), 392, y + 10, D.frame_cmap('Seat 1'))
    D.rows_put(cv, D.F.card_back_shadow(D.F.ZOOM), 528, y + 10, D.frame_cmap('Back'))
    # the deck with Shadow cards inside, and the Debt on a pile
    SR.stack_of_backs_rs(cv, 680, y + 20, 6, 'Seat 1', shadows=2)
    cap('DECK, 2', 676, y + 110)
    cap('SHADOWS IN IT', 676, y + 118)
    SR.stack_of_backs_rs(cv, 760, y + 20, 4, 'Seat 2', top_shadow=True, shadows=1)
    cap('TOP CARD IS', 756, y + 110)
    cap('A SHADOW', 756, y + 118)
    SR.pile_rs(cv, 'Silver', 840, y + 20, 30, debt_on_pile=2)
    SR.pile_rs(cv, 'Riverboat', 920, y + 20, 9, state='owe', slip='TeaHouse')
    cap('DEBT ON PILE', 840, y + 110)
    cap('OWE, SLIP', 920, y + 110)
    # row 5: the new sprites at 3x
    y = 660
    cap('NEW SPRITES AT 3X', 8, y)
    x = 8
    for name, s in R.RS.items():
        w, h = len(s.rows[0]), len(s.rows)
        tmp = Canvas(w, h, None)
        DR.put(tmp, s, 0, 0, 'Omen' if name.startswith('sun') else None)
        cv.rect(x - 3, y + 7, 3 * w + 6, 3 * h + 6, C('Paper') if name.startswith('icon') else C('Panel 3'))
        for j in range(h):
            for i in range(w):
                c = tmp.px[j][i]
                if c is not None:
                    cv.rect(x + 3 * i, y + 10 + 3 * j, 3, 3, c)
        cap(name.upper().replace('_', ' ')[:10], x, y + 16 + 3 * h)
        x += max(3 * w, 40) + 8
    cv.image(2).save(path)
    return cv


def main(out):
    from lib import Canvas as _
    shots = {}
    cv = Canvas(800, 480, C('Desk'))
    setup_rs(cv)
    cv.image(2).save(os.path.join(out, 'dominion-preview-risingsun-setup.png'))
    shots['setup'] = cv
    shots['screens'] = screens_rs(os.path.join(out, 'dominion-risingsun-screens.png'))
    effects_rs(os.path.join(out, 'dominion-risingsun-effects.png'))
    picture_sheet_rs(os.path.join(out, 'dominion-risingsun-pictures.png'))
    frames_sheet(os.path.join(out, 'dominion-risingsun-frames.png'))
    return shots


if __name__ == '__main__':
    import sys
    main(sys.argv[1])
