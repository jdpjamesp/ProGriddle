"""The Rising Sun previews: each screen drawn from the same numbers the design file gives (scene_rs, draw_rs)."""
import os
from lib import Canvas, text_width
from palette import C, T
import draw as D
import draw_rs as DR
import scene as S
import scene_rs as SR
import ui as U
import ui_rs as R
import preview as PV

KINGDOM = ['Fishmonger', 'Aristocrat', 'Riverboat', 'RootCellar', 'Alley', 'Ninja', 'Poet', 'ImperialEnvoy', 'TeaHouse', 'Samurai']
COUNTS = {'Copper': 36, 'Silver': 30, 'Gold': 29, 'Estate': 8, 'Duchy': 8, 'Province': 8, 'Curse': 10,
          'Fishmonger': 10, 'Aristocrat': 8, 'Riverboat': 9, 'RootCellar': 7, 'Alley': 10, 'Ninja': 9, 'Poet': 2,
          'ImperialEnvoy': 10, 'TeaHouse': 8, 'Samurai': 9}

LOG_RS = [
    (3, 'MARY TAKES A SUN', 'sun'),
    (1, 'YOUR TURN 7', 'turn'),
    (1, 'SAMURAI: +1 COIN', None),
    (1, 'YOU PLAY ROOT CELLAR', None),
    (1, ' +3 CARDS, +3 DEBT', 'debt'),
]


def plates_rs(cv, plates):
    for seat, args, debt in plates:
        x, y = S.PLATES[seat - 1]
        SR.plate_rs(cv, seat, x, y, *args, debt=debt)


def trash(cv, count=1, top='Estate'):
    tx, ty = S.TRASH
    S.discard_pile(cv, tx, ty, count, top, 'Back')
    cv.small('TRASH', tx + 28 - 9, ty + 84 + 4, C('Text Dim'))
    S.button(cv, *S.BTN_DETAILS, label='CARDS IN SUPPLY')
    S.button(cv, *S.BTN_HELP, label='HELP AND RULES')


def table_rs(cv):
    """Your turn, action phase: Root Cellar played (3 Debt), Samurai still working from last turn, Poet playable in hand, an Alley
    playable from the deck (the deck's Shadow badge says 1), two Events, Good Harvest asleep with 3 of 8 Suns left."""
    S.backdrop(cv)
    SR.supply_rs(cv, KINGDOM, COUNTS, states={'Ninja': 'hover'})
    plates_rs(cv, [(1, (4, 6, 11, 5, ('current', 'viewed')), 3), (2, (7, 5, 9, 6, ()), 0), (3, (3, 5, 14, 2, ()), 4),
                   (4, (6, 5, 10, 6, ()), 0)])
    trash(cv)
    SR.status_bar_rs(cv, 1, 1, 1, 3, 0, 'PLAY AN ACTION, OR END ACTIONS', cnt_changed=('debt',))
    SR.in_play_rs(cv, ['Samurai'], ['RootCellar'])
    SR.rs_panel(cv, 'GoodHarvest', (3, 8), False, ['Gather', 'Continue'], LOG_RS)
    S.label(cv, 'DECK', S.DECK[0] + 2, 384)
    S.label(cv, 'DISCARD', S.DISCARD[0] + 2, 384)
    SR.stack_of_backs_rs(cv, S.DECK[0], S.DECK[1], 6, 'Seat 1', shadows=1)
    S.discard_pile(cv, S.DISCARD[0], S.DISCARD[1], 9, 'Copper', 'Seat 1')
    hand = [('Poet', 'playable'), ('Copper', 'unplayable'), ('Silver', 'unplayable'), ('Estate', 'unplayable'),
            ('Copper', 'unplayable'), ('Gold', 'unplayable'), ('Copper', 'unplayable')]
    xs = S.hand_xs(len(hand) + 1)
    for (k, st), xx in zip(hand, xs):
        S.hand_card(cv, k, xx, S.HAND_Y, st)
    SR.in_deck(cv, ['Alley'], xs[-1] + 8, {0: 'playable'})
    D.put(cv, U.ALL['cursor_1'], S.KING_X[0] + 30, S.KING_Y[1] + 40)


def table_rs_awake(cv):
    """Your buy phase after Harsh Winter woke: Debt on two piles, you owe 2 so nothing can be bought (the owe mark everywhere),
    PAY DEBT is the way on, and the pointer rests on the Prophecy so its zoom shows in the landscape spot."""
    S.backdrop(cv)
    states = {k: 'owe' for k in KINGDOM + list(S.FIXED)}
    SR.supply_rs(cv, KINGDOM, COUNTS, states=states, debt_piles={'Silver': 2, 'TeaHouse': 2})
    plates_rs(cv, [(1, (6, 0, 9, 8, ('current', 'viewed')), 2), (2, (9, 5, 9, 6, ()), 0), (3, (5, 5, 12, 4, ()), 2),
                   (4, (8, 5, 10, 6, ()), 4)])
    trash(cv, 3, 'Copper')
    SR.status_bar_rs(cv, 0, 1, 5, 2, 1, 'YOU OWE 2: PAY YOUR DEBT BEFORE YOU BUY', hint_col='Text Warn', end_label='END BUYS',
                     auto='disabled', pay='hover')
    SR.in_play_rs(cv, [], ['Litter', 'Silver', 'Silver', 'Copper'])
    SR.rs_panel(cv, 'HarshWinter', (0, 8), True, ['Kintsugi', 'Practice'],
                [(2, 'RICH TAKES THE LAST SUN', 'sun'), (1, 'YOU PLAY 3 TREASURES', None)],
                event_states={'Kintsugi': 'owe', 'Practice': 'owe'})
    S.label(cv, 'DECK', S.DECK[0] + 2, 384)
    S.label(cv, 'DISCARD', S.DISCARD[0] + 2, 384)
    S.stack_of_backs(cv, S.DECK[0], S.DECK[1], 9, 'Seat 1', 'DECK')
    S.discard_pile(cv, S.DISCARD[0], S.DISCARD[1], 8, 'Estate', 'Seat 1')
    for k, xx in zip(['Estate', 'Fishmonger'], S.hand_xs(2)):
        S.hand_card(cv, k, xx, S.HAND_Y, 'unplayable')
    zx, zy = SR.LAND_ZOOM_SPOT
    D.checker(cv, zx + 4, zy + 4, 256, 136, C('Desk Dark'))
    D.draw_card(cv, 'HarshWinter', zx, zy, zoom=True, awake=True)
    D.put(cv, U.ALL['cursor_1'], 690, 270)


def table_rs_eleven(cv):
    """Rich's turn in a game with 11 kingdom piles (Approaching Army dealt Snake Witch as the extra Attack pile), Riverboat's set
    aside card shown as a slip on its pile, a Prophecy with no Events, Rich viewed with 2 Shadow cards in his deck."""
    S.backdrop(cv)
    kingdom = KINGDOM + ['SnakeWitch']
    counts = dict(COUNTS, SnakeWitch=9)
    SR.supply_rs(cv, kingdom, counts, eleven=True, slip='TeaHouse', states={'Gold': 'afford', 'Samurai': 'afford'})
    plates_rs(cv, [(1, (4, 5, 11, 5, ()), 0), (2, (7, 2, 4, 6, ('current', 'viewed')), 1), (3, (3, 5, 14, 2, ()), 0),
                   (4, (6, 5, 10, 6, ()), 0)])
    trash(cv)
    SR.status_bar_rs(cv, 0, 1, 7, 1, 1, 'RICH IS BUYING...', who='RICH', hint_col='Text Dim', end_label='END BUYS',
                     auto='disabled', end='disabled', pay='disabled')
    SR.in_play_rs(cv, ['Riverboat'], ['Ninja', 'Gold', 'Silver', 'Copper'], 'IN PLAY: RICH')
    SR.rs_panel(cv, 'ApproachingArmy', (6, 8), False, [], [(4, 'BRIAN BUYS POET', 'gain'), (2, 'RICH, TURN 9', 'turn'),
                                                            (2, 'RIVERBOAT PLAYS TEA HOUSE', None), (2, 'RICH PLAYS NINJA', None),
                                                            (1, 'YOU DISCARD 2', 'attack'), (2, 'RICH PLAYS 3 TREASURES', None)])
    row = 'Seat 2'
    S.label(cv, 'DECK', S.DECK[0] + 2, 384)
    S.label(cv, 'DISCARD', S.DISCARD[0] + 2, 384)
    SR.stack_of_backs_rs(cv, S.DECK[0], S.DECK[1], 4, row, top_shadow=True, shadows=2)
    S.discard_pile(cv, S.DISCARD[0], S.DISCARD[1], 6, 'Estate', row)
    for xx in S.hand_xs(2):
        S.back_card(cv, xx, S.HAND_Y, row)
    # his Shadow cards are known to be in his deck: their backs are the Shadow back, in his seat row
    PV.ribbon(cv, 148 + 2 * 64 + 8, S.HAND_Y + 20, 'VIEWING RICH', row, 'HAND: 2 CARDS, FACE DOWN')
    S.button(cv, 600, S.HAND_Y + 46, 188, 24, 'BACK TO YOUR HAND (5)')


def main(out):
    jobs = [('dominion-preview-risingsun.png', table_rs), ('dominion-preview-risingsun-awake.png', table_rs_awake),
            ('dominion-preview-risingsun-eleven.png', table_rs_eleven)]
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
