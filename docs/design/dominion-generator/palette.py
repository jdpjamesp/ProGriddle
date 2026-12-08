"""The Dominion palette, "Woodcut and Walnut": every colour the screens and sprites use, by name."""
from pic import PICTURE


def hx(s):
    s = s.strip().lstrip('#')
    return (int(s[0:2], 16), int(s[2:4], 16), int(s[4:6], 16))


def tohex(c):
    return '%02X%02X%02X' % c


INK = '2A1A1C'

# Tone rows: 1 highlight, 2 light, 3 base, 4 shade, 5 edge. All set by hand.
TONE = {
    # card types
    'Treasure': ['FFF0B8', 'F5CD6A', 'DDA43A', 'A26C24', '5E3A16'],
    'Victory': ['F7C6BC', 'E07F76', 'BF4A4E', '86303A', '4A1A22'],
    'Action': ['DCE6EE', 'A9BED3', '7392B4', '4F6789', '2B3A52'],
    'Attack': ['D9C9CC', 'A6939A', '76666F', '50434C', '2C2329'],
    'Reaction': ['CDEFD9', '8FD2B2', '4FA88A', '347460', '1A4036'],
    'Curse': ['E6E0B0', 'BDB476', '8F8648', '625A2E', '35301A'],
    # card backs: one per seat (the seat colour), and the plain back of the supply
    'Back': ['C9B9A0', '8F7A62', '5E4A3C', '3F3029', '231A18'],
    'Seat 1': ['CFE0F6', '8DB2E4', '4E7FC8', '35588F', '1D3050'],
    'Seat 2': ['F8D2C0', 'EC9A78', 'D2643E', '93432B', '4E2418'],
    'Seat 3': ['DDF0C6', 'AED58A', '76AE4E', '4F7A33', '29401B'],
    'Seat 4': ['EAD3F0', 'C79CD6', '9A62AE', '6B4279', '3A2343'],
    # ui
    'Brass': ['FFF1C9', 'F0D08A', 'C99C52', '8C6733', '4A3418'],
    'Panel': ['5A4440', '46332F', '362726', '281C1C', '1A1213'],
    'Button': ['F4E8CB', 'E2CFA4', 'C7AE7C', '8E7650', '4A3A26'],
    'Lit': ['FFFBE0', 'FFEB9A', 'FFD15C', 'D69A2C', '7A4E14'],
    # Rising Sun: six more rows, after the fifteen above so the existing row numbers do not move
    'Duration': ['E6E0F5', 'BCB0E0', '8E7DC2', '614F93', '342A55'],
    'Shadow': ['C2D3D6', '81A1A8', '4F7079', '344C54', '1A282D'],
    'Omen': ['FCE3EA', 'F0B2C3', 'D9839C', '9E546B', '55283A'],
    'Command': ['F0F9DA', 'CBEDA9', 'A6DE7A', '5E9C47', '2B4A22'],
    'Event': ['E6F0EA', 'BFD6CB', '93B4A6', '64837A', '35473F'],
    'Prophecy': ['CBCEEE', '8F95D2', '5C62AA', '3E4278', '212341'],
}
ROWS = list(TONE)
TONE_NOTE = {
    'Treasure': 'treasure frame: ochre gold (every coin in the game is this gold)',
    'Victory': 'victory frame: madder red',
    'Action': 'action frame: woad blue',
    'Attack': 'attack frame: blade steel (Action - Attack cards use this frame)',
    'Reaction': 'reaction frame: verdigris (Action - Reaction cards use this frame)',
    'Curse': 'curse frame: mire olive',
    'Back': 'the supply card back and the empty slot outline',
    'Seat 1': 'seat 1, the human: lapis (plate strip, card back, banner)',
    'Seat 2': 'seat 2: rust',
    'Seat 3': 'seat 3: moss',
    'Seat 4': 'seat 4: plum',
    'Brass': 'panel borders, the coin badge rim, tooled leather studs',
    'Panel': 'panels and plates: dark walnut',
    'Button': 'buttons: a paper face with a brass shade',
    'Lit': 'the lamp light: playable glow, current turn, the lit phase, the selected tick',
    'Duration': 'Rising Sun. duration frame: wisteria (Action - Duration and Action - Duration - Attack cards use this frame)',
    'Shadow': 'Rising Sun. shadow frame: night river; also the Shadow mark on a deck',
    'Omen': 'Rising Sun. omen frame: dawn rose; the Sun tokens; a Prophecy that is awake is drawn in this row',
    'Command': 'Rising Sun. command frame: young bamboo',
    'Event': 'Rising Sun. event frame (landscape): celadon',
    'Prophecy': 'Rising Sun. prophecy frame (landscape) while it sleeps: night indigo',
}
RS_ROWS = ['Duration', 'Shadow', 'Omen', 'Command', 'Event', 'Prophecy']
SEATS = ['Seat 1', 'Seat 2', 'Seat 3', 'Seat 4']

# Single colours
SINGLE = [
    ('Table', [
        ('Desk Dark', '160F11', 'the canvas edge and the deep shadow under cards'),
        ('Desk', '21171A', 'the walnut desk, the backdrop'),
        ('Desk Grain', '2A1D20', 'the long grain streaks of the desk'),
        ('Mat', '33211F', 'the leather mats (supply, your area); tooled border inside them'),
        ('Mat Light', '3E2925', 'the mat\'s top edge and the zone labels\' plate'),
        ('Mat Stud', '6E4E34', 'the tooled dot border of a mat'),
        ('Slot', '6B4D45', 'the empty pile outline (dashes) and a placeholder card'),
        ('Dim Shadow', '0E0A0B', 'card shadow (1 px offset, 2 rows below)'),
    ]),
    ('Ink and paper', [
        ('Ink', INK, 'the keyline round every card, plate and picture; text on paper'),
        ('Paper', 'F4E8CB', 'the title plate, the price strip, the rules area'),
        ('Paper Light', 'FFF8E6', 'the plate bevel, top and left'),
        ('Paper Shade', 'D9C9A3', 'the plate bevel, bottom and right'),
        ('Rule', 'B9A57E', 'a hairline rule on paper (between rules text paragraphs)'),
    ]),
    ('Text', [
        ('Text', 'F2E6C8', 'normal text on dark'),
        ('Text Dim', 'AE9C88', 'labels, the log\'s older lines, counts of other players'),
        ('Text Hi', 'FFD15C', 'highlighted text, numbers that matter (coins), the hint verb'),
        ('Text Warn', 'FF7A59', 'the cannot reason, a negative score, an attack in the log'),
        ('Text Good', 'A8DA86', 'a gain in the log, a positive change'),
        ('Text Ink', INK, 'text on paper and on buttons'),
    ]),
    ('Marks', [
        ('Coin', 'DDA43A', 'the coin face (= Treasure 3)'),
        ('Coin Light', 'FFF0B8', 'the coin glint (= Treasure 1)'),
        ('Coin Edge', '5E3A16', 'the coin rim (= Treasure 5)'),
        ('VP', 'BF4A4E', 'the victory point shield (= Victory 3)'),
        ('Badge', '1E1416', 'the count badge plate'),
        ('Badge Rim', 'C99C52', 'the count badge rim (= Brass 3)'),
        ('Lock', 'A6939A', 'the padlock on a too expensive pile'),
        ('Glow', 'FFD15C', 'the playable ring (= Lit 3)'),
        ('Glow Dim', '8A6420', 'the outer dotted ring of the playable glow'),
        ('Select', 'FFFBE0', 'the selected ring (= Lit 1)'),
        ('Hover', 'F2E6C8', 'the hover ring'),
        ('Danger', 'E0533F', 'the cannot flash border, a trashed card\'s crumbs'),
        ('Confetti 1', 'FFD15C', 'winner confetti'),
        ('Confetti 2', 'E07F76', 'winner confetti'),
        ('Confetti 3', '8FD2B2', 'winner confetti'),
        ('Confetti 4', 'A9BED3', 'winner confetti'),
    ]),
    ('Faces', [
        ('Skin 1', 'F2C9A0', 'skin, light'), ('Skin 2', 'D9A070', 'skin, shade'), ('Skin 3', 'A8704A', 'skin, deep'),
        ('Skin 4', 'B07A52', 'skin, second tone'), ('Skin 5', '7E5234', 'skin, second tone shade'),
        ('Hair 1', '5A3A24', 'hair, brown'), ('Hair 2', 'C9C2B4', 'hair, grey'), ('Hair 3', 'D98A3A', 'hair, ginger'),
        ('Hair 4', '2E2226', 'hair, black'),
        ('Eye', '1E1416', 'eyes'), ('Cheek', 'E8907A', 'cheeks'), ('White', 'FFF8E6', 'eye whites, glints'),
    ]),
    ('Rising Sun', [
        ('Debt', '3A1418', 'the Debt diamond\'s face: deep oxblood'),
        ('Debt Rim', 'E0533F', 'the Debt diamond\'s rim (= Danger: owing is the one thing that stops a buy)'),
        ('Debt Text', 'FFB8A0', 'the Debt number and the light edge of the diamond'),
        ('Sun Disc', 'FFF8E6', 'the rising sun on a Sun token (= Paper Light)'),
        ('Sun Spent', '5A4440', 'a Sun token that is gone: its empty tile (= Panel 1)'),
    ]),
]
NAMED = {}
NOTE = {}
GROUP_OF = {}
for g, items in SINGLE:
    for n, h, note in items:
        NAMED[n] = h
        NOTE[n] = note
        GROUP_OF[n] = g
for r, t in TONE.items():
    for i, h in enumerate(t):
        NAMED['%s %d' % (r, i + 1)] = h
for k, n, h in PICTURE:
    NAMED['Pic ' + n] = h


def C(name):
    return hx(NAMED[name])


def T(row, i):
    return hx(TONE[row][i - 1])


def count_distinct():
    return len(set(v.upper() for v in NAMED.values()))

# text on a seat coloured banner: Paper with a tone 5 shadow, but Ink on the light moss of seat 3
SEAT_TEXT = {'Seat 1': 'Paper', 'Seat 2': 'Paper', 'Seat 3': 'Ink', 'Seat 4': 'Paper'}
