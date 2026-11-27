"""The preview images: each screen drawn from the same numbers the design file gives."""
import os
from lib import Canvas, text_width
from palette import C, T
import draw as D
import scene as S
import ui as U

COUNTS = {'Copper': 39, 'Silver': 31, 'Gold': 28, 'Estate': 8, 'Duchy': 8, 'Province': 7, 'Curse': 10,
          'Cellar': 10, 'Moat': 9, 'Village': 7, 'Woodcutter': 10, 'Workshop': 10, 'Smithy': 8, 'Militia': 9,
          'Remodel': 10, 'Market': 2, 'CouncilRoom': 0}

LOG_HUMAN = [
    (4, 'BRIAN BUYS SILVER', 'gain'),
    (1, 'YOUR TURN 6', 'turn'),
    (1, 'YOU PLAY VILLAGE', None),
    (1, ' DRAW 1, +2 ACTIONS', None),
    (1, 'YOU PLAY SMITHY', None),
    (1, ' DRAW 3', None),
]


def base_table(cv, plates, counts=COUNTS, states=None, trash=(2, 'Estate')):
    S.backdrop(cv)
    S.supply(cv, counts, states)
    S.right_column(cv, plates, trash[0], trash[1])


def table_human(cv):
    plates = [(1, (5, 7, 9, 4, ('current', 'viewed'))), (2, (8, 4, 12, 3, ())), (3, (3, 5, 14, 0, ())), (4, (6, 5, 10, 6, ()))]
    base_table(cv, plates, states={'Smithy': 'hover'})
    S.status_bar(cv, 1, 1, 0, 0, 'PLAY AN ACTION CARD, OR END ACTIONS')
    x, y, w, h = S.INPLAY
    S.panel(cv, x, y, w, h, 'IN PLAY')
    for i, (k, xx) in enumerate(zip(['Village', 'Smithy'], S.inplay_xs(2))):
        S.shadow(cv, xx, S.INPLAY_CARDS[1], 56, 80)
        D.draw_card(cv, k, xx, S.INPLAY_CARDS[1])
    S.log(cv, LOG_HUMAN)
    S.your_area(cv, None, 9, 4, 'Copper')
    hand = [('Militia', 'playable'), ('Market', 'playable'), ('Copper', 'unplayable'), ('Copper', 'unplayable'),
            ('Silver', 'unplayable'), ('Estate', 'unplayable'), ('Gold', 'unplayable')]
    for (k, st), xx in zip(hand, S.hand_xs(len(hand))):
        S.hand_card(cv, k, xx, S.HAND_Y, st)
    # hovering the Smithy pile: its zoom
    zx, zy = S.zoom_place(S.KING_X[0], S.KING_Y[1])
    S.zoom_at(cv, 'Smithy', zx, zy)
    D.put(cv, U.ALL['cursor_1'], S.KING_X[0] + 30, S.KING_Y[1] + 40)


def table_choice(cv):
    plates = [(1, (5, 7, 2, 4, ('current', 'viewed', 'waiting'))), (2, (8, 4, 12, 3, ())), (3, (3, 5, 14, 0, ())), (4, (6, 5, 10, 6, ()))]
    base_table(cv, plates)
    S.status_bar(cv, 1, 1, 0, 0, 'CHOOSE CARDS TO DISCARD', auto='disabled', end='disabled')
    S.your_area(cv, None, 2, 4, 'Copper')
    S.dim_all(cv, 0, 0, S.W, 380)
    # the dialog: over the status bar and the play area
    x, y, w, h = 148, 188, 644, 188
    S.panel(cv, x, y, w, h, fill='Panel 3')
    D.checker(cv, x + 10, y + 10, 128, 176, C('Desk Dark'))
    D.draw_card(cv, 'Cellar', x + 6, y + 6, zoom=True)
    tx = x + 148
    cv.text('CELLAR', tx, y + 10, C('Text Hi'), 2)
    cv.text('DISCARD ANY NUMBER OF CARDS FROM YOUR HAND,', tx, y + 34, C('Text'))
    cv.text('THEN DRAW THAT MANY.', tx, y + 46, C('Text'))
    cv.text('CLICK CARDS IN YOUR HAND TO PICK THEM.', tx, y + 64, C('Text Dim'))
    # the pick counter
    cv.text('PICKED', tx, y + 92, C('Text Dim'))
    cv.text('2', tx + 44, y + 86, C('Text Hi'), 3)
    cv.text('OF 0 TO 6', tx + 64, y + 92, C('Text Dim'))
    S.button(cv, tx, y + 148, 180, 24, 'DISCARD 2, DRAW 2', primary=True)
    S.button(cv, tx + 192, y + 148, 120, 24, 'NONE')
    S.button(cv, tx + 324, y + 148, 140, 24, 'UNDO PICKS', state='hover')
    hand = [('Estate', 'selected'), ('Copper', 'normal'), ('Estate', 'selected'), ('Silver', 'normal'), ('Smithy', 'normal'), ('Copper', 'hover')]
    for (k, st), xx in zip(hand, S.hand_xs(len(hand))):
        S.hand_card(cv, k, xx, S.HAND_Y, st)
    D.put(cv, U.ALL['cursor_1'], S.hand_xs(6)[5] + 28, S.HAND_Y + 30)


LOG_RICH = [
    (1, 'YOU BUY SILVER', 'gain'),
    (2, 'RICH, TURN 6', 'turn'),
    (2, 'RICH PLAYS VILLAGE', None),
    (2, ' DRAW 1, +2 ACTIONS', None),
    (2, 'RICH PLAYS MILITIA, +2', None),
    (3, 'MARY SHOWS MOAT: SAFE', None),
    (4, 'BRIAN DISCARDS 2', 'attack'),
    (2, 'RICH PLAYS 3 TREASURES', None),
]


def table_opponent(cv):
    plates = [(1, (5, 5, 9, 4, ())), (2, (8, 2, 12, 3, ('current', 'viewed'))), (3, (3, 5, 14, 0, ())), (4, (6, 3, 10, 8, ()))]
    base_table(cv, plates, states={'Gold': 'hover'})
    S.status_bar(cv, 1, 1, 6, 1, 'RICH IS BUYING...', who='RICH', hint_col='Text Dim', end_label='END BUYS', auto='disabled', end='disabled')
    x, y, w, h = S.INPLAY
    S.panel(cv, x, y, w, h, 'IN PLAY: RICH')
    played = ['Village', 'Militia', 'Copper', 'Silver', 'Copper']
    for k, xx in zip(played, S.inplay_xs(len(played))):
        S.shadow(cv, xx, S.INPLAY_CARDS[1], 56, 80)
        D.draw_card(cv, k, xx, S.INPLAY_CARDS[1])
    S.log(cv, LOG_RICH)
    # the viewed player is Rich: the deck, discard and the hand face down; a seat ribbon marks it
    row = 'Seat 2'
    S.label(cv, 'DECK', S.DECK[0] + 2, 384)
    S.label(cv, 'DISCARD', S.DISCARD[0] + 2, 384)
    S.stack_of_backs(cv, S.DECK[0], S.DECK[1], 12, row, 'DECK')
    S.discard_pile(cv, S.DISCARD[0], S.DISCARD[1], 3, 'Estate', row)
    for xx in S.hand_xs(2):
        S.back_card(cv, xx, S.HAND_Y, row)
    ribbon(cv, 148 + 2 * 64 + 8, S.HAND_Y + 20, 'VIEWING RICH', row, 'HAND: 2 CARDS, FACE DOWN')
    # your hand, tucked away: a tab at the bottom right that brings you back
    tab_x = 600
    S.button(cv, tab_x, S.HAND_Y + 46, 188, 24, 'BACK TO YOUR HAND (5)')
    # the gold pile, hovered by nothing: Rich's buy is about to be shown with a Lit ring
    S.pile(cv, 'Gold', *S.FIXED['Gold'], 28, 'afford')


def ribbon(cv, x, y, title, row, sub):
    """The viewed area ribbon: a seat coloured banner 2x title, and a dim line under it."""
    w = text_width(title, 2) + 24
    cv.rect(x, y, w, 20, C('Ink'))
    cv.rect(x + 1, y + 1, w - 2, 18, T(row, 3))
    cv.rect(x + 1, y + 1, w - 2, 1, T(row, 2))
    cv.rect(x + 1, y + 18, w - 2, 1, T(row, 4))
    # swallowtail at the right end
    for j in range(6):
        for i in range(6 - abs(j - 0)):
            pass
    from palette import SEAT_TEXT
    if SEAT_TEXT[row] == 'Paper':
        cv.text(title, x + 13, y + 4, T(row, 5), 2)
    cv.text(title, x + 12, y + 3, C(SEAT_TEXT[row]), 2)
    cv.text(sub, x, y + 26, C('Text Dim'))


def details(cv):
    S.backdrop(cv, mats=False)
    title = 'CARDS IN SUPPLY'
    cv.text(title, (S.W - text_width(title, 2)) // 2, 10, C('Text Hi'), 2)
    sub = 'THE TEN KINGDOM CARDS OF THIS GAME, CHEAPEST FIRST'
    cv.text(sub, (S.W - text_width(sub)) // 2, 28, C('Text Dim'))
    for i, k in enumerate(S.KINGDOM):
        x = 48 + 144 * (i % 5)
        y = 40 + 188 * (i // 5)
        D.checker(cv, x + 4, y + 4, 128, 176, C('Desk Dark'))
        D.draw_card(cv, k, x, y, zoom=True)
    S.button(cv, 48, 424, 160, 24, 'SHOW BASIC CARDS')
    foot = 'ALSO IN THE SUPPLY: 3 TREASURES, 3 VICTORY CARDS, CURSES'
    cv.text(foot, 220, 432, C('Text Dim'))
    S.button(cv, 632, 424, 120, 24, 'BACK', primary=True)


def title(cv):
    S.backdrop(cv, mats=False)
    # a soft pool of lamp light: three rings of Mat colours behind the title (drawn once)
    cx, cy = 400, 150
    for r, col in ((250, 'Desk Grain'), (190, 'Mat'), (130, 'Mat Light')):
        for y in range(max(0, cy - r), min(480, cy + r)):
            for x in range(max(0, cx - 2 * r), min(800, cx + 2 * r)):
                if ((x - cx) / 2.0) ** 2 + (y - cy) ** 2 < r * r and (x + y) % (2 if col != 'Desk Grain' else 2) == 0:
                    cv.put(x, y, C(col))
    # the title on a woodcut ribbon
    t = TITLE()
    k = 3
    tw = text_width(t, k)
    rx, ry, rw, rh = 400 - tw // 2 - 28, 84, tw + 56, 40
    cv.rect(rx - 12, ry + 8, 16, rh, C('Ink'))
    cv.rect(rx - 11, ry + 9, 14, rh - 2, T('Victory', 4))
    cv.rect(rx + rw - 4, ry + 8, 16, rh, C('Ink'))
    cv.rect(rx + rw - 3, ry + 9, 14, rh - 2, T('Victory', 4))
    for j in range(rh):
        d = 6 - abs(j - rh // 2) * 6 // (rh // 2)
        for i in range(max(0, d)):
            cv.put(rx - 12 + i, ry + 8 + j, C('Desk'))
            cv.put(rx + rw + 11 - i, ry + 8 + j, C('Desk'))
    cv.rect(rx, ry, rw, rh, C('Ink'))
    cv.rect(rx + 1, ry + 1, rw - 2, rh - 2, T('Victory', 3))
    cv.rect(rx + 1, ry + 1, rw - 2, 2, T('Victory', 2))
    cv.rect(rx + 1, ry + rh - 3, rw - 2, 2, T('Victory', 4))
    cv.text(t, 400 - tw // 2 + 2, ry + 11 + 2, C('Ink'), k)
    cv.text(t, 400 - tw // 2, ry + 11, T('Treasure', 1), k, outline=C('Ink'), bottom=T('Treasure', 3))
    sub = 'A DECK BUILDING GAME OF COINS, CASTLES AND CUNNING'
    cv.text(sub, 400 - text_width(sub) // 2, 136, C('Text'))
    # the fan of five cards being dealt (frame 18 of the intro: four have landed, the fifth in flight)
    fan = ['Village', 'Market', 'Gold', 'Smithy', 'Province']
    for i, k in enumerate(fan[:4]):
        x = 400 - 2 * 64 - 28 + i * 64
        y = 176 + abs(i - 2) * 6
        S.shadow(cv, x, y, 56, 80)
        D.draw_card(cv, k, x, y)
    # the fifth card, flipping: drawn as a narrowed back (the flip is a horizontal squash, see the effects)
    x = 400 + 2 * 64 - 28
    sq = 0.4
    w = int(56 * sq)
    cv.rect(x + 28 - w // 2, 184, w, 80, C('Ink'))
    cv.rect(x + 28 - w // 2 + 1, 185, w - 2, 78, T('Back', 3))
    cv.rect(x + 28 - w // 2 + 1, 185, 1, 78, T('Back', 2))
    # the deck it came from
    S.stack_of_backs(cv, 372, 300, 30, 'Back', '')
    blink = 'CLICK OR PRESS SPACE TO PLAY'
    cv.text(blink, 400 - text_width(blink, 2) // 2, 404, C('Text Hi'), 2)
    hint = 'MOUSE: CLICK TO PLAY AND BUY.  RIGHT CLICK: ZOOM.  H: HELP.  ESC: MENU'
    cv.text(hint, 400 - text_width(hint) // 2, 430, C('Text Dim'))
    foot = 'PROGRIDDLE ARCADE'
    cv.small(foot, 400 - (len(foot) * 4 - 1) // 2, 466, C('Text Dim'))


def TITLE():
    return S.TITLE_TEXT


def end_screen(cv):
    S.backdrop(cv, mats=False)
    x, y, w, h = 120, 40, 560, 400
    S.panel(cv, x, y, w, h, fill='Panel 3')
    t = 'THE GAME IS OVER'
    cv.text(t, 400 - text_width(t, 2) // 2, y + 12, C('Text Hi'), 2)
    sub = 'THE PROVINCES RAN OUT ON TURN 18'
    cv.text(sub, 400 - text_width(sub) // 2, y + 32, C('Text Dim'))
    # the column heads: small card icons of each victory kind
    cols = [('Province', 6), ('Duchy', 3), ('Estate', 1), ('Curse', -1), (None, 0)]
    hx0 = x + 210
    for i, (k, v) in enumerate(cols):
        cx = hx0 + i * 56
        nm = D.CARD[k][1] if k else 'OTHER'
        cv.small(nm, cx + 14 - (len(nm) * 4 - 1) // 2, y + 56, C('Text Dim'))
    cv.small('POINTS', x + 492, y + 56, C('Text Dim'))
    rows = [(2, 'RICH', [3, 2, 3, 0, 0], True), (1, 'YOU', [3, 1, 4, 1, 0], False), (4, 'BRIAN', [2, 2, 3, 2, 0], False),
            (3, 'MARY', [1, 3, 5, 0, 0], False)]
    rows = [(s, n, v, sum(a * b for a, b in zip(v, (6, 3, 1, -1, 0))), win) for s, n, v, win in rows]
    rows.sort(key=lambda r: -r[3])
    for i, (seat, name, nums, total, win) in enumerate(rows):
        ry = y + 70 + i * 72
        row = 'Seat %d' % seat
        if win:
            cv.rect(x + 8, ry, w - 16, 64, C('Ink'))
            cv.rect(x + 9, ry + 1, w - 18, 62, C('Panel 2'))
            S.ring(cv, x + 8, ry, w - 16, 64, C('Lit 3'), 0)
            S.ring(cv, x + 8, ry, w - 16, 64, C('Lit 4'), 1)
        else:
            cv.rect(x + 8, ry, w - 16, 64, C('Panel 4'))
        cv.rect(x + 8, ry, 4, 64, T(row, 3))
        # portrait at 2x in a seat frame
        cv.rect(x + 22, ry + 6, 52, 52, C('Ink'))
        cv.rect(x + 23, ry + 7, 50, 50, T(row, 5))
        face = U.ALL['face_' + S.PEOPLE[seat][1]]
        for j, line in enumerate(face.rows):
            for k2, ch in enumerate(line):
                if ch != '.':
                    cv.rect(x + 24 + k2 * 2, ry + 8 + j * 2, 2, 2, D.colour_of(face, ch))
        if win:
            D.put(cv, U.ALL['crown'], x + 36, ry - 14)
        cv.text(name, x + 86, ry + 12, C('Text Hi') if win else C('Text'), 2)
        cv.text('WINNER' if win else ['', 'SECOND', 'THIRD', 'FOURTH'][i], x + 86, ry + 34, C('Lit 3') if win else C('Text Dim'))
        for c, n in enumerate(nums):
            cx = hx0 + c * 56
            s = 'X%d' % n
            cv.text(str(n), cx + 8, ry + 20, C('Text') if n else C('Text Dim'), 2)
        s = str(total)
        cv.text(s, x + 540 - text_width(s, 3), ry + 16, C('Text Hi') if win else C('Text'), 3)
        D.put(cv, U.ALL['vp'], x + 540 - text_width(s, 3) - 12, ry + 24)
    S.button(cv, 400 - 80, y + h - 36, 160, 24, 'PLAY AGAIN', primary=True)
    S.button(cv, x + 12, y + h - 36, 120, 24, 'SEE DECKS')
    S.button(cv, x + w - 132, y + h - 36, 120, 24, 'MAIN MENU')
    # confetti: 40 particles, single pixels and 2 px lines
    import random
    rnd = random.Random(7)
    for i in range(40):
        px = rnd.randint(130, 670)
        py = rnd.randint(60, 300)
        col = C('Confetti %d' % (1 + i % 4))
        cv.put(px, py, col)
        if i % 3 == 0:
            cv.put(px + 1, py, col)
        if i % 3 == 1:
            cv.put(px, py + 1, col)


def main(out):
    jobs = [('dominion-preview.png', table_human), ('dominion-preview-choice.png', table_choice),
            ('dominion-preview-opponent.png', table_opponent), ('dominion-preview-details.png', details),
            ('dominion-preview-title.png', title), ('dominion-preview-end.png', end_screen)]
    canv = {}
    for name, f in jobs:
        cv = Canvas(S.W, S.H, C('Desk'))
        f(cv)
        cv.image(2).save(os.path.join(out, name))
        canv[name] = cv
    return canv


if __name__ == '__main__':
    import sys
    main(sys.argv[1] if len(sys.argv) > 1 else '.')
