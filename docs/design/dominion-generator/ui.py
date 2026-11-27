"""Every small sprite: type icons, glance tokens, coins, counters, the count badge, portraits, the lamp,
the trash, the cursor, the crown, the padlock, the tick, arrows."""
from pic import ellipse, disc, rect, poly, capsule, minus


class Spr:
    def __init__(self, name, rows, legend, note='', group='', origin=(0, 0), row=None):
        self.name, self.rows, self.legend, self.note, self.group, self.origin, self.row = name, rows, legend, note, group, origin, row
        self.width, self.height = len(rows[0]), len(rows)
        for r in rows:
            assert len(r) == self.width, (name, r, self.width)

    def used(self):
        return sorted(set(ch for r in self.rows for ch in r if ch != '.'))


def G(s):
    rows = [r.strip() for r in s.strip('\n').split('\n')]
    return [r for r in rows if r]


ALL = {}


def add(s):
    ALL[s.name] = s
    return s


PAPER = {'A': 'Ink', 'B': 'Paper', 'C': 'Paper Shade'}

# ---- type icons 7 x 7: paper on ink, so they read on every band colour and in the log
ICONS = {
    'coin': G('''
        ..AAA..
        .ABBBA.
        ABBCBBA
        ABCACBA
        ABBCBCA
        .ABCCA.
        ..AAA..'''),
    'banner': G('''
        AAAAAAA
        ABBBBBA
        ABBABCA
        ABAAACA
        ABBCBCA
        ABCACCA
        AA.A.AA'''),
    'scroll': G('''
        .AAAAAA
        ABABBBA
        AABBBBA
        .ABAABA
        .ABBBBA
        .ABAACA
        AAAAAA.'''),
    'sword': G('''
        .....AA
        ....ABA
        ...ABA.
        A.ABA..
        .ACA...
        .AAA...
        A..A...'''),
    'shield': G('''
        AAAAAAA
        ABBABBA
        ABBABCA
        AAAAAAA
        .ABACA.
        ..ACA..
        ...A...'''),
    'skull': G('''
        .AAAAA.
        ABBBBBA
        AAABAAA
        AAABAAA
        .ABABA.
        .ABBCA.
        .AAAAA.'''),
}
TYPE_ICON = {'Treasure': 'coin', 'Victory': 'banner', 'Action': 'scroll', 'Attack': 'sword', 'Reaction': 'shield', 'Curse': 'skull'}
for k, rows in ICONS.items():
    add(Spr('icon_' + k, rows, PAPER, 'type icon: %s' % [t for t, v in TYPE_ICON.items() if v == k][0], 'icon', (0, 0)))

# ---- glance tokens 5 x 5, drawn on the price strip after a "+1" in the 3 x 5 font
TOK = {
    'card': (G('''
        AAA..
        ABAAA
        ABABA
        AAABA
        ..AAA'''), 'a card (+1 CARD): two cards, one behind the other'),
    'action': (G('''
        A....
        AA...
        ABA..
        AA...
        A....'''), 'an action (+1 ACTION): a play arrow'),
    'buy': (G('''
        .A.A.
        ..A..
        .ABA.
        ABBBA
        .AAA.'''), 'a buy (+1 BUY): a purse'),
    'coin': (G('''
        .EEE.
        EFFFE
        EFAFE
        EFFFE
        .EEE.'''), 'a coin (+1 COIN)'),
    'vp': (G('''
        GGGGG
        GHHHG
        GHHHG
        .GHG.
        ..G..'''), 'a victory point'),
}
for k, (rows, note) in TOK.items():
    add(Spr('tok_' + k, rows, {'A': 'Ink', 'B': 'Paper', 'E': 'Treasure 5', 'F': 'Treasure 3', 'G': 'Victory 5', 'H': 'Victory 3'},
            'glance token: ' + note, 'token'))


# ---- coins
def coin_rows(n, glint=False):
    g = [['.'] * n for _ in range(n)]
    r = n / 2.0
    for j in range(n):
        for i in range(n):
            d = ((i + 0.5 - r) ** 2 + (j + 0.5 - r) ** 2) ** 0.5
            if d <= r:
                ch = '3'
                if d > r - 1.0:
                    ch = '5'
                elif d > r - 2.0 and n > 8:
                    ch = '4' if (i + j) > n - 1 else '2'
                elif (i + j) < n * 0.6 and d > r - 2.6:
                    ch = '2'
                g[j][i] = ch
    if glint:
        g[int(n * 0.28)][int(n * 0.3)] = '1'
        g[int(n * 0.28) - 1][int(n * 0.3)] = '1'
        g[int(n * 0.28) + 1][int(n * 0.3)] = '1'
        g[int(n * 0.28)][int(n * 0.3) - 1] = '1'
        g[int(n * 0.28)][int(n * 0.3) + 1] = '1'
    else:
        g[int(n * 0.28)][int(n * 0.3)] = '1'
    return [''.join(r) for r in g]


add(Spr('coin_1', coin_rows(8), {}, 'the coin: the coin counter and in text ("COSTS (coin) 4"). Frame 1.', 'coin', (0, 0), 'Treasure'))
add(Spr('coin_2', coin_rows(8, True), {}, 'the coin, frame 2: the glint. Shown for 120 ms every 2.4 s on the coin counter only.', 'coin', (0, 0), 'Treasure'))
add(Spr('cost_13', coin_rows(13), {}, 'the cost badge of a table card, at (5, 47) on the card. The digit is 3 x 5 in Ink, centred: x + 5, y + 4.', 'coin', (0, 0), 'Treasure'))
add(Spr('cost_16', coin_rows(16), {}, 'the cost badge of a zoom card, at (7, 6) on the card. The digit is 5 x 7 in Ink at x + 5, y + 5 (a 2 digit cost is not in this game).', 'coin', (0, 0), 'Treasure'))

# ---- counters 12 x 12 (the status bar), each with a "just changed" frame: brighter, with a glint and a rim of Lit
CNT_LEG = {'A': 'Ink', 'B': 'Paper', 'C': 'Paper Shade', 'D': 'Action 3', 'E': 'Action 4', 'F': 'Treasure 3', 'G': 'Treasure 5',
           'H': 'Treasure 2', 'I': 'Lit 1', 'J': 'Lit 3', 'K': 'Victory 3', 'L': 'Victory 4'}
add(Spr('cnt_action_1', G('''
    ..AAAAAAA...
    .ABBBBBBBA..
    .ABDDDDDBA..
    .ABDBBBDBA..
    .ABDBBBBDBA.
    .ABDBBBBBDBA
    .ABDBBBBDBA.
    .ABDBBBDBA..
    .ABDDDDDBA..
    .ABBBBBBBA..
    ..AAAAAAA...
    ............'''), CNT_LEG, 'actions counter: a woad play tab', 'counter'))
add(Spr('cnt_buy_1', G('''
    ...AA.AA....
    ....AAA.....
    ...ABBBA....
    ..ABBBBBA...
    .ABBKKKBBA..
    .ABKKKKKBA..
    ABBKKBKKBBA.
    ABBKKKKKBBA.
    ABBBKKKBBBA.
    .ACBBBBBCA..
    ..AAAAAAA...
    ............'''), CNT_LEG, 'buys counter: a purse with a red seal', 'counter'))
add(Spr('cnt_coin_1', G('''
    ...GGGGG....
    ..GHHHHFG...
    .GHHFFFFFG..
    GHHFGGGFFFG.
    GHFFGFFFFFG.
    GHFFGGGFFFG.
    GHFFFFFGFFG.
    GHFFGGGFFFG.
    .GFFFFFFFG..
    ..GFFFFFG...
    ...GGGGG....
    ............'''), CNT_LEG, 'coins counter: a struck coin', 'counter'))


def changed(rows):
    """The "just changed" frame: the outermost keyline becomes Lit 3 and a Lit 1 star goes in the top right corner."""
    g = [list(r) for r in rows]
    h, w = len(g), len(g[0])
    for j in range(h):
        for i in range(w):
            if g[j][i] in 'AG':
                out = any(not (0 <= j + dj < h and 0 <= i + di < w) or g[j + dj][i + di] == '.' for di, dj in ((1, 0), (-1, 0), (0, 1), (0, -1)))
                if out:
                    g[j][i] = 'J'
    for (i, j) in ((10, 0), (10, 1), (10, 2), (9, 1), (11, 1)):
        g[j][i] = 'I'
    return [''.join(r) for r in g]


for k in ('action', 'buy', 'coin'):
    s = ALL['cnt_%s_1' % k]
    add(Spr('cnt_%s_2' % k, changed(s.rows), CNT_LEG, 'the %s counter, "just changed": shown for 400 ms after the number changes' % k, 'counter'))

add(Spr('vp', G('''
    AAAAAAAA
    AKKKKKKA
    AKBBBBLA
    AKKBBKLA
    .AKKBLA.
    .AKKKLA.
    ..AKLA..
    ...AA...'''), CNT_LEG, 'the victory point icon: a red shield with a white chevron (scores, the end screen)', 'icon8'))

PILE = {'A': 'Ink', 'B': 'Paper', 'C': 'Paper Shade', 'D': 'Back 3', 'E': 'Back 2', 'F': 'Back 4', 'G': 'Text Dim'}
add(Spr('ico_deck', G('''
    ..AAAAAAAA..
    ..ADDDDDDA..
    .AADEEEEDA..
    .ADADEEDDA..
    AADADDDDDA..
    ADADADDDDA..
    ADADAFFFFA..
    ADADAAAAAA..
    ADAFFFFFA...
    ADAAAAAAA...
    AFFFFFFA....
    AAAAAAAA....'''), PILE, 'the deck count label: three backs stacked', 'pileicon'))
add(Spr('ico_discard', G('''
    ...AAAAAAA..
    ..ABBBBBBA..
    .AABBBBBBA..
    ABABCCCCBA..
    ABABBBBBBA..
    ABABCCCCBA..
    ABABBBBBBA..
    ABABCCCBBA..
    ABAAAAAAAA..
    ABBBBBBBA...
    AAAAAAAAA...
    ............'''), PILE, 'the discard count label: face up cards, fanned', 'pileicon'))
add(Spr('ico_hand', G('''
    ....A.A.....
    ...ABABA.A..
    ...ABABAABA.
    .A.ABABABA..
    ABAABBBBBA..
    .ABABBBBBA..
    .ABBBBBBBA..
    ..ABBBBBA...
    ..ABBBBCA...
    ...ABBCA....
    ...AAAAA....
    ............'''), PILE, 'the hand count label: an open hand', 'pileicon'))

# ---- the lamp: whose turn it is (two frames, 500 ms each)
LAMP = {'A': 'Ink', 'B': 'Brass 2', 'C': 'Brass 3', 'D': 'Brass 4', 'E': 'Lit 1', 'F': 'Lit 3', 'G': 'Lit 4', 'H': 'Glow Dim'}
add(Spr('lamp_1', G('''
    ....AAA.....
    ...ABBCA....
    ..ADCCCDA...
    .AEEFFFFGA..
    .AEFFFFFGA..
    .AFFFFFFGA..
    .AFFFFFGGA..
    ..AGGGGGA...
    ...ADDDA....
    ..ACCCCDA...
    ..AAAAAAA...
    ............'''), LAMP, 'the turn lamp, frame 1: on the current player\'s plate', 'lamp'))
add(Spr('lamp_2', G('''
    ....AAA.....
    ...ABBCA..H.
    ..ADCCCDA.H.
    .AEEEFFFGA..
    HAEEFFFFGAH.
    .AEFFFFFGA..
    .AFFFFFGGA..
    H.AGGGGGA.H.
    ...ADDDA....
    ..ACCCCDA...
    ..AAAAAAA...
    ............'''), LAMP, 'the turn lamp, frame 2: brighter, four rays of Glow Dim', 'lamp'))

# ---- padlock, tick, close, arrows
add(Spr('lock', G('''
    ..AAA..
    .ABBBA.
    .AB.BA.
    AAAAAAA
    ACCCCDA
    ACCACDA
    ACCACDA
    ADDDDDA
    AAAAAAA'''), {'A': 'Ink', 'B': 'Lock', 'C': 'Brass 3', 'D': 'Brass 4'}, 'too expensive: the padlock, on the cost coin of a pile (at card x + 8, y + 48)', 'mark'))
add(Spr('tick', G('''
    .AAAAAAA.
    AFFFFFFEA
    AFFFFFAEA
    AFFFFAEEA
    AEAFAEEFA
    AEEAEEFFA
    AFEEEFFFA
    AFFFFFFFA
    .AAAAAAA.'''), {'A': 'Ink', 'E': 'Ink', 'F': 'Lit 1'}, 'selected: a tick on a lamp paper tab, at the card\'s top right (x + 44, y + 3)', 'mark'))
add(Spr('nope', G('''
    .AAAAAAA.
    ADDDDDDDA
    ADADDDADA
    ADDADADDA
    ADDDADDDA
    ADDADADDA
    ADADDDADA
    ADDDDDDDA
    .AAAAAAA.'''), {'A': 'Ink', 'D': 'Danger'}, 'the cannot mark: shown for 300 ms at the card\'s top right in place of the tick', 'mark'))
add(Spr('arrow_up', G('''
    ...A...
    ..ABA..
    .ABBBA.
    ABBBBBA
    AAABAAA
    ..ABA..
    ..AAA..'''), {'A': 'Ink', 'B': 'Button 1'}, 'scroll up (scroll down is this grid upside down)', 'mark'))
add(Spr('close', G('''
    AAAAAAAAA
    ABBBBBBCA
    ABABBBACA
    ABBABACCA
    ABBBACCCA
    ABBACACCA
    ABACCCACA
    ABCCCCCCA
    AAAAAAAAA'''), {'A': 'Ink', 'B': 'Button 1', 'C': 'Button 3'}, 'the close box of a panel (top right, 4 px in)', 'mark'))

# ---- the trash: a wooden bin
TRASH = {'A': 'Ink', 'B': 'Pic Wood Light', 'C': 'Pic Wood', 'D': 'Pic Wood Dark', 'E': 'Pic Stone', 'F': 'Pic Stone Dark',
         'G': 'Paper', 'H': 'Paper Shade', 'I': 'Victory 3', 'J': 'Treasure 3', 'K': 'Action 3'}


def trash_rows(full):
    g = [['.'] * 24 for _ in range(24)]

    def S(m, ch):
        for x, y in m:
            if 0 <= x < 24 and 0 <= y < 24:
                g[y][x] = ch
    body = poly([(3, 8), (21, 8), (19, 23), (5, 23)])
    S([(x + dx, y + dy) for x, y in body for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))], 'A')
    S(body, 'C')
    for x, y in body:
        if x % 4 == 1:
            g[y][x] = 'D'
        if x % 4 == 2 and y > 9:
            g[y][x] = 'B'
    for x in range(3, 22):
        g[12][x] = 'F' if g[12][x] != '.' else '.'
        g[19][x] = 'F' if g[19][x] != '.' else '.'
    S(rect(1, 6, 22, 3), 'E')
    for x in range(1, 23):
        g[5][x] = 'A'
        g[9][x] = 'A'
        g[6][x] = 'B' if x < 22 else 'A'
    g[6][0] = g[7][0] = g[8][0] = 'A'
    g[6][23] = g[7][23] = g[8][23] = 'A'
    if full:
        # card corners sticking out of the top, crumpled
        for (x0, ch) in ((4, 'G'), (10, 'J'), (15, 'I')):
            pts = rect(x0, 1, 5, 4)
            S([(x + dx, y + dy) for x, y in pts for dx, dy in ((1, 0), (-1, 0), (0, -1))], 'A')
            S(pts, ch)
            g[1][x0] = 'H' if ch == 'G' else ch
        g[2][6] = 'H'
    return [''.join(r) for r in g]


add(Spr('trash_empty', trash_rows(False), TRASH, 'the trash, empty (label TRASH under it, count to its right)', 'trash'))
add(Spr('trash_full', trash_rows(True), TRASH, 'the trash with cards in it (any count above 0)', 'trash'))

# ---- the cursor
CUR = {'A': 'Ink', 'B': 'Paper', 'C': 'Paper Shade', 'D': 'Danger'}
add(Spr('cursor_1', G('''
    .AA.........
    .ABA........
    .ABA........
    .ABAAA......
    .ABABAAA....
    AABABABAA...
    ABBBBBBBA...
    ABBBBBBBA...
    .ABBBBBCA...
    ..ABBBBCA...
    ...ABBCA....
    ...AAAAA....'''), CUR, 'the pointing hand, origin (2, 0) at the finger tip', 'cursor', (2, 0)))
add(Spr('cursor_2', G('''
    ............
    .AA.........
    .ABA........
    .ABAAAA.....
    .ABABABAA...
    AABABABABA..
    ABBBBBBBBA..
    ABBBBBBBA...
    .ABBBBBCA...
    ..ABBBBCA...
    ...ABBCA....
    ...AAAAA....'''), CUR, 'the hand pressed (a click): 1 px lower, fingers curled; 80 ms', 'cursor', (2, 1)))
add(Spr('cursor_no_1', G('''
    .AA.........
    .ABA........
    .ABA...AAA..
    .ABAAAADDDA.
    .ABABAADADDA
    AABABABDDADA
    ABBBBBBADDDA
    ABBBBBBBADA.
    .ABBBBBCAA..
    ..ABBBBCA...
    ...ABBCA....
    ...AAAAA....'''), CUR, 'cannot: the hand with a red no sign, frame 1 (150 ms)', 'cursor', (2, 0)))
add(Spr('cursor_no_2', G('''
    ..AA........
    ..ABA.......
    ..ABA..AAA..
    ..ABAAADDDA.
    ..ABABADADDA
    .AABABADDADA
    .ABBBBBADDDA
    .ABBBBBBADA.
    ..ABBBBBAA..
    ...ABBBBA...
    ....ABBA....
    ....AAAA....'''), CUR, 'cannot, frame 2: shifted 1 px right (the shake: 1, 2, 1, 2, 1 at 50 ms)', 'cursor', (3, 0)))

# ---- the crown and laurel (the winner)
CROWN = {'A': 'Ink', '1': 'Treasure 1', '2': 'Treasure 2', '3': 'Treasure 3', '4': 'Treasure 4', 'E': 'Victory 3', 'F': 'Reaction 2',
         'G': 'Pic Leaf', 'H': 'Pic Leaf Light', 'I': 'Pic Leaf Dark'}


def crown_rows():
    g = [['.'] * 24 for _ in range(24)]

    def S(m, ch):
        for x, y in m:
            if 0 <= x < 24 and 0 <= y < 24:
                g[y][x] = ch
    # laurel: leaves round the bottom
    for side in (-1, 1):
        for k in range(5):
            cx = 12 + side * (10 - k * 0.6) - side * (k * 0.3)
            cy = 22 - k * 3.4
            cx = 12 + side * (9.5 - abs(k - 1) * 0.4) if k < 4 else 12 + side * 8
            leaf = ellipse(cx, cy, 2.2, 1.4)
            S([(x + a, y + b) for x, y in leaf for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))], 'A')
            S(leaf, 'G')
            x0 = int(cx - 1) if side < 0 else int(cx)
            g[int(cy - 0.5)][x0] = 'H'
    crown = poly([(4, 18), (4, 7), (8, 12), (12, 4), (16, 12), (20, 7), (20, 18)])
    S([(x + a, y + b) for x, y in crown for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))], 'A')
    S(crown, '3')
    for x, y in crown:
        if g[y - 1][x] == 'A' or (x < 24 and g[y][x - 1] == 'A'):
            g[y][x] = '2'
        if y >= 17 or g[y][x + 1] == 'A':
            g[y][x] = '4'
    for x in range(5, 20):
        g[15][x] = '4'
        g[14][x] = '2'
    for (x, y) in ((4, 6), (12, 3), (20, 6)):
        g[y][x] = '1'
    g[11][12] = 'E'
    g[12][12] = 'E'
    g[11][11] = 'A'
    g[12][13] = 'A'
    g[13][8] = 'F'
    g[13][16] = 'F'
    return [''.join(r) for r in g]


add(Spr('crown', crown_rows(), CROWN, 'the winner\'s crown and laurel: above the winner\'s portrait on the end screen', 'crown'))


# ---- portraits 24 x 24
FACE = {'A': 'Ink', 'B': 'White', 'C': 'Cheek', 'E': 'Eye', '1': '', '2': '', '3': '', '4': '', '5': ''}


def portrait(skin, hair, seat, kind, think=False):
    """kind: you, cautious, greedy, scheming. Legend letters: A Ink, B White, C Cheek, S/T/U skin light, shade, deep,
    H/I hair, 1 to 5 the seat row (clothes), K Brass 2 (chain), L Paper Shade (spectacles), M Treasure 3 (coin)."""
    g = [['.'] * 24 for _ in range(24)]

    def S(m, ch, outline=True):
        if outline:
            for x, y in m:
                for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    xx, yy = x + a, y + b
                    if 0 <= xx < 24 and 0 <= yy < 24 and g[yy][xx] == '.':
                        g[yy][xx] = 'A'
        for x, y in m:
            if 0 <= x < 24 and 0 <= y < 24:
                g[y][x] = ch

    def P(x, y, ch):
        if 0 <= x < 24 and 0 <= y < 24:
            g[y][x] = ch
    # shoulders in the seat colour
    S(ellipse(12, 25, 11, 6.5), '3')
    for x in range(24):
        for y in range(19, 24):
            if g[y][x] == '3' and (y == 19 or g[y - 1][x] in 'A.'):
                g[y][x] = '2'
            if g[y][x] == '3' and x > 16:
                g[y][x] = '4'
    # neck and head
    wide = {'you': 6.2, 'cautious': 6.0, 'greedy': 7.2, 'scheming': 5.2}[kind]
    tall = {'you': 7.4, 'cautious': 7.2, 'greedy': 7.0, 'scheming': 8.0}[kind]
    S(rect(10, 15, 4, 4), 'T')
    head = ellipse(12, 11, wide, tall)
    S(head, 'S')
    for x, y in head:
        if x >= 12 + wide * 0.45 or y >= 11 + tall * 0.7:
            g[y][x] = 'T'
    ey = 11
    if kind == 'you':
        # a lapis cap with a feather, a friendly smile
        cap = minus(ellipse(12, 6, 7.4, 4.6), rect(0, 7, 24, 10))
        S(cap, '3')
        S(rect(4, 6, 16, 2), '2')
        S(capsule((17, 4), (21, 0), 0.8), 'B', outline=False)
        P(5, 8, 'H'); P(5, 9, 'H'); P(18, 8, 'H'); P(18, 9, 'H')
        for x in (9, 14):
            P(x, ey, 'E'); P(x, ey - 1 if not think else ey - 1, 'B' if think else 'S')
        if think:
            P(9, ey, 'B'); P(14, ey, 'B'); P(9, ey - 1, 'E'); P(14, ey - 1, 'E')
        P(10, 15, 'A'); P(11, 16, 'A'); P(12, 16, 'A'); P(13, 15, 'A')
        P(8, 13, 'C'); P(15, 13, 'C')
    elif kind == 'cautious':
        # grey hair in a bun, round spectacles, a worried small mouth, a moss shawl
        S(ellipse(12, 2.5, 3, 2.2), 'H')
        hairm = minus(ellipse(12, 8, 7, 5.5), rect(0, 9, 24, 10))
        S(hairm, 'H')
        for y in range(7, 14):
            P(5, y, 'H'); P(18, y, 'H')
        P(6, 9, 'H'); P(17, 9, 'H')
        for cx in (9, 14):
            for (a, b) in ((-2, -1), (-1, -2), (0, -2), (1, -1), (-2, 0), (1, 0), (-1, 1), (0, 1)):
                P(cx + a, ey + b, 'L')
            P(cx - 1 + (0 if not think else 0), ey - 1 if think else ey, 'E')
            P(cx, ey - 1 if think else ey, 'E') if False else None
        P(11, ey - 1, 'L'); P(12, ey - 1, 'L')
        P(11, 15, 'A'); P(12, 15, 'A')
        P(9, 6 + 3, 'H')
    elif kind == 'greedy':
        # ginger hair and a big beard, a wide grin, a gold chain with a coin
        S(minus(ellipse(12, 6, 7.6, 4.6), rect(0, 7, 24, 10)), 'H')
        beard = minus(ellipse(12, 14.5, 7.4, 5.0), rect(0, 0, 24, 13))
        S(beard, 'H')
        for x in range(6, 19):
            if g[13][x] == 'S' or g[13][x] == 'T':
                pass
        for x in range(9, 16):
            P(x, 15, 'A')
        for x in range(10, 15):
            P(x, 16, 'B')
        P(9, 16, 'A'); P(15, 16, 'A')
        for x in range(10, 15):
            P(x, 17, 'A')
        for x in (9, 14):
            P(x, ey if not think else ey - 1, 'E')
            P(x + 1, ey if not think else ey - 1, 'E')
            P(x, ey - 2, 'I'); P(x + 1, ey - 2, 'I')
        P(7, 13, 'C'); P(17, 13, 'C')
        for x in range(7, 18):
            if 19 <= 20:
                P(x, 20 + (1 if 9 < x < 15 else 0), 'K')
        S(disc(12, 22, 1.6), 'M')
    elif kind == 'scheming':
        # black slicked hair with a widow's peak, a raised eyebrow, a thin moustache, a plum hood
        hood = minus(ellipse(12, 11, 9.5, 11), ellipse(12, 12, 6.6, 8.6))
        hood = [(x, y) for x, y in hood if y < 20]
        S(hood, '4')
        for x, y in hood:
            if x < 10 and y < 12:
                g[y][x] = '3'
        S(poly([(6, 8), (12, 3), (18, 8), (12, 6.5)]), 'H')
        P(8, 9, 'A'); P(9, 9, 'A'); P(10, 9, 'A')  # flat brow
        P(14, 8, 'A'); P(15, 7, 'A'); P(16, 8, 'A')  # raised brow
        for x in (9, 15):
            P(x, ey if not think else ey - 1, 'E')
            P(x - 1, ey if not think else ey - 1, 'B')
        for x in range(9, 16):
            P(x, 14, 'I')
        P(8, 15, 'I'); P(16, 15, 'I')
        P(11, 16, 'A'); P(12, 16, 'A'); P(13, 16, 'A'); P(14, 15, 'A')
    if think:
        # a thought: three dots rising to the top right
        for (x, y) in ((19, 4), (21, 2), (22, 0)):
            P(x, y, 'B')
            P(x + 1, y, 'B') if x < 22 else None
    return [''.join(r) for r in g]


PEOPLE = [
    # seat, kind, name in the preview, skin, hair (light, dark), note
    (1, 'you', 'YOU', 1, ('Hair 1', 'Hair 1'), 'you: a young merchant in a lapis cap with a feather; a friendly smile'),
    (2, 'greedy', 'RICH', 2, ('Hair 3', 'Hair 1'), 'the greedy one (MEDIUM): a big ginger beard, a wide grin, a gold chain with a coin'),
    (3, 'cautious', 'MARY', 1, ('Hair 2', 'Hair 2'), 'the cautious one (EASY): grey hair in a bun, round spectacles, a small worried mouth'),
    (4, 'scheming', 'BRIAN', 2, ('Hair 4', 'Hair 4'), 'the schemer (HARD): a plum hood, a widow\'s peak, one eyebrow raised, a thin moustache'),
]
for seat, kind, name, skin, hair, note in PEOPLE:
    leg = {'A': 'Ink', 'B': 'White', 'C': 'Cheek', 'E': 'Eye', 'S': 'Skin 1' if skin == 1 else 'Skin 4',
           'T': 'Skin 2' if skin == 1 else 'Skin 5', 'H': hair[0], 'I': hair[1], 'K': 'Brass 2', 'L': 'Paper Shade', 'M': 'Treasure 3'}
    add(Spr('face_%s' % kind, portrait(skin, hair, seat, kind), leg, 'portrait: ' + note, 'face', (0, 0), 'Seat %d' % seat))
    add(Spr('face_%s_think' % kind, portrait(skin, hair, seat, kind, True), leg,
            'portrait, thinking: eyes up and a rising thought (while this player decides; 2 frames with the plain one, 400 ms each)', 'face', (0, 0), 'Seat %d' % seat))
