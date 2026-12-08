"""Rising Sun's small sprites: the six new type icons, the Debt diamond (badges, counter, token, the owe mark), the Sun token,
and the small Debt diamond. Kept in RS (not ui.ALL) so the classic sprite sheet and its order do not change."""
from ui import Spr, G, PAPER, changed, ICONS

RS = {}


def add(s):
    RS[s.name] = s
    return s


# ---- type icons 7 x 7, paper on ink like the others
RS_ICONS = {
    'hourglass': (G('''
        AAAAAAA
        ABBBBBA
        .ABCBA.
        ..ACA..
        .ABCBA.
        ABCCCBA
        AAAAAAA'''), 'Duration: an hourglass'),
    'moon': (G('''
        ..AAAA.
        .ABBBA.
        ABBAA..
        ABA....
        ABBAA..
        .ABCBA.
        ..AAAA.'''), 'Shadow: a crescent moon'),
    'sun': (G('''
        A..A..A
        .A.A.A.
        .......
        .AAAAA.
        ABBBBBA
        ABBCBBA
        AAAAAAA'''), 'Omen: the sun rising over the horizon, three rays'),
    'fan': (G('''
        .AAAAA.
        ABBBBBA
        ABBCBBA
        ABCCCBA
        .AAAAA.
        ...A...
        ..AAA..'''), 'Command: a commander\'s round fan on its handle'),
    'ticket': (G('''
        AAAAAAA
        ABBBBBA
        .ABBBA.
        ABBCBBA
        .ABBBA.
        ABBBBBA
        AAAAAAA'''), 'Event: a ticket, notched at the sides (a thing you buy and never own)'),
    'eye': (G('''
        .......
        ..AAA..
        .ABBBA.
        ABAAABA
        .ABCBA.
        ..AAA..
        .......'''), 'Prophecy: an open eye'),
}
RS_TYPE_ICON = {'Duration': 'hourglass', 'Shadow': 'moon', 'Omen': 'sun', 'Command': 'fan', 'Event': 'ticket', 'Prophecy': 'eye'}
for k, (rows, note) in RS_ICONS.items():
    add(Spr('icon_' + k, rows, PAPER, 'type icon: ' + note, 'icon', (0, 0)))


# ---- the Debt diamond: Ink outline, a Debt Rim line, a Debt face, a Debt Text glint on the top left edge
DEBT_LEG = {'A': 'Ink', 'R': 'Debt Rim', 'D': 'Debt', 'T': 'Debt Text', 'I': 'Lit 1', 'J': 'Lit 3', 'B': 'Paper'}


def diamond(n, glint=True):
    """A diamond n x n (n odd or even): Ink edge, a 1 px Debt Rim inside it, the Debt face; the top left rim is Debt Text."""
    g = [['.'] * n for _ in range(n)]
    c = (n - 1) / 2.0
    r = c + 0.5
    for j in range(n):
        for i in range(n):
            d = abs(i - c) + abs(j - c)
            if d <= r:
                ch = 'D'
                if d > r - 1.0:
                    ch = 'A'
                elif d > r - 2.0:
                    ch = 'T' if (glint and i <= c and j <= c) else 'R'
                g[j][i] = ch
    return [''.join(x) for x in g]


add(Spr('debt_13', diamond(13), DEBT_LEG, 'the Debt cost badge of a table card, in place of the coin at (5, 47). The digit is 3 x 5 in Debt Text, '
        'centred: x + 5, y + 4. A diamond, so it is never read as a coin, even in grey', 'coin', (0, 0)))
add(Spr('debt_16', diamond(16), DEBT_LEG, 'the Debt cost badge of a zoom card, in place of the coin at (7, 6). The digit is 5 x 7 in Debt Text '
        'at x + 5, y + 5', 'coin', (0, 0)))
_cnt = [r + '.' for r in diamond(11)] + ['............']
add(Spr('cnt_debt_1', _cnt, DEBT_LEG, 'the Debt counter on the status bar: the diamond (shown only while you owe)', 'counter'))
add(Spr('cnt_debt_2', changed(_cnt), DEBT_LEG, 'the Debt counter, "just changed": 400 ms after the Debt changes', 'counter'))
add(Spr('debt_9', diamond(9), DEBT_LEG, 'the small Debt diamond: on a player plate at (150, 23) beside that player\'s Debt (5 x 7 Text Warn at (161, 25)), '
        'shown only while they owe', 'mark', (0, 0)))
add(Spr('tok_debt', G('''
    ..A..
    .ARA.
    ARDRA
    .ARA.
    ..A..'''), DEBT_LEG, 'glance token: Debt (+2 [debt] means you take 2 Debt)', 'token'))
_owe = diamond(9, glint=False)
_owe = [r if j != 4 else r[:2] + 'BBBBB' + r[7:] for j, r in enumerate(_owe)]
add(Spr('owe', _owe, DEBT_LEG, 'you owe: on a pile\'s cost coin in place of the padlock (at card x + 8, y + 48) while you have Debt, so no pile can be bought', 'mark'))


# ---- the Sun token 9 x 9: a square tile of dawn, the sun half risen over an Ink horizon
SUN_LEG = {'A': 'Ink', 'S': 'Sun Disc', 'E': 'Sun Spent', 'F': 'Text Dim'}


def sun_tile(spent=False):
    g = [['.'] * 9 for _ in range(9)]
    for j in range(9):
        for i in range(9):
            if i in (0, 8) or j in (0, 8):
                g[j][i] = 'A'
            elif spent:
                g[j][i] = 'E'
            else:
                g[j][i] = '2' if j <= 2 else ('3' if j <= 5 else '4')
    for j in range(1, 6):
        for i in range(1, 8):
            d = ((i - 4) ** 2 + (j - 6) ** 2) ** 0.5
            if d <= 3.2:
                g[j][i] = ('F' if d > 2.2 else 'E') if spent else 'S'
    for i in range(1, 8):
        g[6][i] = 'F' if spent else 'A'
    if not spent:
        g[7][2] = g[7][6] = '5'
    return [''.join(x) for x in g]


add(Spr('sun_1', sun_tile(), SUN_LEG, 'a Sun token: a tile of dawn (Omen row) with the sun half risen over an Ink horizon. Not round and not gold, '
        'so it is never a coin', 'sun', (0, 0), 'Omen'))
add(Spr('sun_0', sun_tile(True), SUN_LEG, 'a Sun token that has been taken: the empty tile, the sun only an outline', 'sun', (0, 0)))
add(Spr('sun_pip', G('''
    .....
    .SSS.
    SSSSS
    AAAAA
    .....'''), SUN_LEG, 'the small sun: one Sun on a table size Prophecy card', 'token'))


SIZES_RS = {'sun': (9, 9)}
