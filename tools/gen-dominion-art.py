"""Writes the art and colour classes of Dominion from the designer's file, so the code and the design cannot disagree.

From the repository root:   python tools/gen-dominion-art.py

It reads docs/design/dominion-art.md (the tone rows, the single colours, the picture palette and every sprite block) and writes into
src/ProGriddle/Games/Dominion: DominionTint, DominionRow, DominionLook, DominionSprite, DominionArt, DominionPackedFrames and
DominionPackedPictures. Those seven files are generated: change the design file and run this again, do not edit them by hand.

A sprite is cells, row by row, one character a cell, as the design draws it: '.' is transparent, the digits 1 to 5 are the five tones of a
tone row that the painter chooses when it draws the sprite (a card frame in its type's row, a back in a seat's row), and a letter is one
fixed colour, which DominionArt:Palette gives for that sprite as "A=2A1A1C;B=F4E8CB". The sprites are big (the zoom frames are 22528
cells), so they are stored run length packed: every run is the cell (the tones 1 to 5 as ! # $ % &) followed by its length when that is
more than 1. DominionArt:Cells unpacks them."""
import os
import re

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DOC = os.path.join(ROOT, 'docs', 'design', 'dominion-art.md')
OUT = os.path.join(ROOT, 'src', 'ProGriddle', 'Games', 'Dominion')

lines = open(DOC, encoding='utf-8').read().split('\n')

TONE_SYMBOLS = '!#$%&'   # the packed form of the tones 1 to 5 (a digit in a packed string is always a run length)

# a sprite whose heading name would be an ABL keyword or too bare gets a name of our own
RENAME = {'close': 'CloseBox', 'lock': 'Padlock', 'vp': 'VictoryPoint'}


def pascal(name):
    return ''.join(p[:1].upper() + p[1:] for p in re.split(r'[_ ]+', name.strip()) if p)


def span(start_pat, end_pat):
    a = next(i for i, l in enumerate(lines) if re.match(start_pat, l))
    b = next(i for i in range(a + 1, len(lines)) if re.match(end_pat, lines[i]))
    return lines[a:b]


# ---------------------------------------------------------------- the tone rows (section 2.1)
rows = []   # (Name, [5 hex])
for l in span(r'### 2\.1 ', r'### 2\.2 '):
    m = re.match(r'\| ([A-Za-z0-9 ]+?) \| `([0-9A-F]{6})` \| `([0-9A-F]{6})` \| `([0-9A-F]{6})` \| `([0-9A-F]{6})` \| `([0-9A-F]{6})` \|', l)
    if m and m.group(1) != 'Row':
        rows.append((pascal(m.group(1)), [m.group(i) for i in range(2, 7)]))
row_names = [n for n, _ in rows]
assert len(rows) == 21, len(rows)

# ---------------------------------------------------------------- the single colours (section 2.2)
singles = []   # (Name, hex)
for l in span(r'### 2\.2 ', r'### 2\.3 '):
    m = re.match(r'\| ([A-Za-z0-9 ]+?) \| `([0-9A-F]{6})` \|', l)
    if m and m.group(1) != 'Name':
        singles.append((pascal(m.group(1)), m.group(2)))

# ---------------------------------------------------------------- the picture palette (section 2.3): letter -> hex, and a name for each colour
picture_letters = {}   # letter -> hex
for l in span(r'### 2\.3 ', r'## 3\. '):
    m = re.match(r'\| `([A-Z])` \| ([A-Za-z0-9 ]+?) \| `([0-9A-F]{6})` \|', l)
    if m:
        picture_letters[m.group(1)] = m.group(3)
        singles.append(('Pic' + pascal(m.group(2)), m.group(3)))
assert len(picture_letters) == 24, len(picture_letters)

names = [n for n, _ in singles]
assert len(set(names)) == len(names), 'a colour name is used twice: ' + str([n for n in names if names.count(n) > 1])
hex_to_name = {}
for n, h in singles:
    hex_to_name.setdefault(h, n)

single_hex = dict(singles)
extra = {}   # a colour a sprite names by value that is in no single colour: hex -> name


def tint_for(hex_):
    if hex_ in hex_to_name:
        return hex_to_name[hex_]
    extra.setdefault(hex_, 'Fixed' + hex_)
    return extra[hex_]


# ---------------------------------------------------------------- the sprites
sprites = []   # (Name, w, h, ox, oy, picture rows, mapping letter -> tint name, group)
i = 0
while i < len(lines):
    m = re.match(r'#### (\w+) \((\d+) x (\d+)(?:, (?:origin|top left) \((\d+), (\d+)\))?\)', lines[i])
    if m:
        raw, w, h = m.group(1), int(m.group(2)), int(m.group(3))
        ox = int(m.group(4)) if m.group(4) else 0
        oy = int(m.group(5)) if m.group(5) else 0
        j = i + 1
        legend = ''
        while not lines[j].startswith('```'):
            if lines[j].startswith('Legend:'):
                legend = lines[j]
            j += 1
        mapping = {}
        if 'picture palette' in legend:
            for letter, hx in picture_letters.items():
                mapping[letter] = tint_for(hx)
        for lm in re.finditer(r'`([A-Za-z])` ([A-Za-z0-9\' ]+?) `([0-9A-Fa-f]{6})`', legend):
            mapping[lm.group(1)] = tint_for(lm.group(3).upper())
        # a legend may name a colour without its value ("`A` Ink."): find it by name among the single colours
        for lm in re.finditer(r'`([A-Za-z])` ([A-Za-z][A-Za-z0-9 ]*?)(?=[.;,]|$)', legend):
            if lm.group(1) not in mapping and pascal(lm.group(2)) in single_hex:
                mapping[lm.group(1)] = tint_for(single_hex[pascal(lm.group(2))])
        k = j + 1
        pic = []
        while not lines[k].startswith('```'):
            pic.append(lines[k])
            k += 1
        assert len(pic) == h and all(len(r) == w for r in pic), (raw, len(pic), h, [len(r) for r in pic][:3])
        for r in pic:
            for ch in r:
                assert ch == '.' or ch in '12345' or ch in mapping, '%s: no colour for %s (%s)' % (raw, ch, legend)
        # ABL compares strings without regard to case, so a sprite that uses a letter in both cases gets the lower case one renamed
        seen = {}
        spare = [c for c in '?@^_<>:;,|' if c not in mapping]
        rename = {}
        for ch in sorted(set(c for r in pic for c in r if c.isalpha())):
            if ch.upper() in seen:
                rename[ch] = spare.pop(0)
            seen[ch.upper()] = ch
        if rename:
            pic = [''.join(rename.get(c, c) for c in r) for r in pic]
            for old_ch, new_ch in rename.items():
                mapping[new_ch] = mapping.pop(old_ch)
        group = 'Pictures' if raw.startswith('pic_') else 'Frames'
        sprites.append((RENAME.get(raw, pascal(raw)), w, h, ox, oy, pic, mapping, group))
        i = k
    i += 1
assert len(sprites) == 262, len(sprites)
assert len(set(s[0] for s in sprites)) == len(sprites), 'a sprite name is used twice'

tints = names + sorted(extra.values())
extra_hex = {v: k for k, v in extra.items()}
single_hex = dict(singles)

HEADER = ('/* GENERATED by tools/gen-dominion-art.py from docs/design/dominion-art.md. Change the design file and run the\n'
          '   script, never edit this file by hand. */\n')


def write(fname, text):
    with open(os.path.join(OUT, fname), 'w', encoding='utf-8', newline='\r\n') as f:
        f.write(text)


def pack(pic):
    """Run length packs the cells of a sprite: a symbol, then its run length when that is more than 1."""
    flat = ''.join(pic)
    out = []
    n = 0
    while n < len(flat):
        ch = flat[n]
        run = 1
        while n + run < len(flat) and flat[n + run] == ch:
            run += 1
        out.append((TONE_SYMBOLS[int(ch) - 1] if ch in '12345' else ch) + (str(run) if run > 1 else ''))
        n += run
    return ''.join(out)


# ---------------------------------------------------------------- DominionTint
t = HEADER + '/* The single colours of the Dominion look ("Woodcut and Walnut"), by name, in the order of the palette of the design. Names that\n'
t += '   start Pic are the colours of the card pictures, and names that start Fixed are colours a sprite names that no palette entry has. */\n'
t += 'ENUM ProGriddle.Games.Dominion.DominionTint:\n\n    DEFINE ENUM '
t += '\n                '.join((n + ' = 0') if k == 0 else n for k, n in enumerate(tints))
t += '.\n\nEND ENUM.\n'
write('DominionTint.cls', t)

# ---------------------------------------------------------------- DominionRow
r = HEADER + '/* The tone rows of the Dominion look: five colours each, from the highlight (tone 1) to the edge (tone 5). A card frame is drawn\n'
r += '   in the row of its type, a card back in the row of a seat. A sprite uses the digits 1 to 5 for the tones of whichever row it is drawn with. */\n'
r += 'ENUM ProGriddle.Games.Dominion.DominionRow:\n\n    DEFINE ENUM '
r += '\n                '.join((n + ' = 0') if k == 0 else n for k, n in enumerate(row_names))
r += '.\n\nEND ENUM.\n'
write('DominionRow.cls', r)

# ---------------------------------------------------------------- DominionLook
L = HEADER + '''/* The colours of Dominion, in one place (as DominionRules holds the numbers). The look is "Woodcut and Walnut": a dark walnut desk
   under a lamp, with cream woodcut cards as the only bright things. The canvas is 800 x 480 and is shown at 2x. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionLook FINAL:

    /* The width of the canvas in pixels. */
    METHOD PUBLIC STATIC INTEGER Width():
        RETURN 800.
    END METHOD.

    /* The height of the canvas in pixels. */
    METHOD PUBLIC STATIC INTEGER Height():
        RETURN 480.
    END METHOD.

    /* The 0xRRGGBB number of a colour. */
    METHOD PUBLIC STATIC INTEGER Colour(INPUT poTint AS DominionTint):
        CASE poTint:
'''
for n, h in singles:
    L += '            WHEN DominionTint:%s THEN RETURN 0x%s.\n' % (n, h)
for n in sorted(extra.values()):
    L += '            WHEN DominionTint:%s THEN RETURN 0x%s.\n' % (n, extra_hex[n])
L += '''            OTHERWISE UNDO, THROW NEW GridException("Dominion has no colour for " + STRING(poTint)).
        END CASE.
    END METHOD.

    /* The colour of tone piTone (1 highlight to 5 edge) of a tone row. */
    METHOD PUBLIC STATIC INTEGER Tone(INPUT poRow AS DominionRow, INPUT piTone AS INTEGER):
        IF piTone = ? OR piTone < 1 OR piTone > 5 THEN UNDO, THROW NEW GridException("A tone is 1 to 5, not " + STRING(piTone)).
        CASE poRow:
'''
for n, hs in rows:
    L += '            WHEN DominionRow:%s THEN RETURN (IF piTone = 1 THEN 0x%s ELSE IF piTone = 2 THEN 0x%s ELSE IF piTone = 3 THEN 0x%s ELSE IF piTone = 4 THEN 0x%s ELSE 0x%s).\n' % ((n,) + tuple(hs))
L += '''            OTHERWISE UNDO, THROW NEW GridException("Dominion has no tone row " + STRING(poRow)).
        END CASE.
    END METHOD.

END CLASS.
'''
write('DominionLook.cls', L)

# ---------------------------------------------------------------- DominionSprite
s = HEADER + '/* The sprites of the Dominion look, by name (an enum, so a sprite has a type and a number). DominionArt holds their cells. */\n'
s += 'ENUM ProGriddle.Games.Dominion.DominionSprite:\n\n    DEFINE ENUM '
s += '\n                '.join((sp[0] + ' = 0') if k == 0 else sp[0] for k, sp in enumerate(sprites))
s += '.\n\nEND ENUM.\n'
write('DominionSprite.cls', s)

# ---------------------------------------------------------------- the packed cells, in two classes (each sprite is a string of its own)
for group in ('Frames', 'Pictures'):
    P = HEADER + '''/* The run length packed cells of the %s of Dominion, one string each. DominionArt:Cells unpacks them: use that, not this. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionPacked%s FINAL:

    /* The packed cells of a sprite of this group (the pictures of the cards, or everything else). */
    METHOD PUBLIC STATIC CHARACTER Packed(INPUT poSprite AS DominionSprite):
        CASE poSprite:
''' % ('card pictures' if group == 'Pictures' else 'frames, backs, icons and everything that is not a card picture', group)
    for nm, w, h, ox, oy, pic, mapping, g in sprites:
        if g == group:
            packed = pack(pic)
            assert len(packed) < 30000, nm
            P += '            WHEN DominionSprite:%s THEN RETURN "%s".\n' % (nm, packed)
    P += '            OTHERWISE UNDO, THROW NEW GridException("%s has no packed sprite " + STRING(poSprite)).\n        END CASE.\n    END METHOD.\n\nEND CLASS.\n' % group
    write('DominionPacked%s.cls' % group, P)

# ---------------------------------------------------------------- DominionArt
A = HEADER + '''/* The sprites of Dominion: their sizes, their origins, their cells and their fixed colours. A sprite is Width times Height cells, row
   by row: '.' is a cell with nothing in it, the digits 1 to 5 are the tones of the tone row the painter draws the sprite with (a card
   frame in its type's row, a back in a seat's row), and any other character is a fixed colour that Palette names. The origin is the
   cell that goes on the place of the thing (the top left corner, except for a cursor, whose origin is the finger tip). */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionArt FINAL:

    /* How many sprites there are. */
    METHOD PUBLIC STATIC INTEGER Count():
        RETURN %d.
    END METHOD.

''' % len(sprites)
for label, idx, what in (('Width', 1, 'The width of a sprite in cells.'), ('Height', 2, 'The height of a sprite in cells.'),
                         ('OriginX', 3, "The column of the cell that goes on the sprite's place."),
                         ('OriginY', 4, "The row of the cell that goes on the sprite's place.")):
    A += '    /* %s */\n    METHOD PUBLIC STATIC INTEGER %s(INPUT poSprite AS DominionSprite):\n        CASE poSprite:\n' % (what, label)
    for sp in sprites:
        A += '            WHEN DominionSprite:%s THEN RETURN %d.\n' % (sp[0], sp[idx])
    A += '            OTHERWISE UNDO, THROW NEW GridException("Dominion has no sprite " + STRING(poSprite)).\n        END CASE.\n    END METHOD.\n\n'
A += '    /* The fixed colours of a sprite, as "letter=RRGGBB" pairs separated by semicolons (a sprite with no fixed colour gives an empty string). */\n    METHOD PUBLIC STATIC CHARACTER Palette(INPUT poSprite AS DominionSprite):\n        CASE poSprite:\n'
for nm, w, h, ox, oy, pic, mapping, g in sprites:
    letters = sorted(set(ch for row in pic for ch in row if ch != '.' and ch not in '12345'))
    pairs = []
    for ch in letters:
        tn = mapping[ch]
        pairs.append('%s=%s' % (ch, extra_hex[tn] if tn in extra_hex else single_hex[tn]))
    A += '            WHEN DominionSprite:%s THEN RETURN "%s".\n' % (nm, ';'.join(pairs))
A += '''            OTHERWISE UNDO, THROW NEW GridException("Dominion has no sprite " + STRING(poSprite)).
        END CASE.
    END METHOD.

    /* True for the pictures of the cards (the sprites whose name starts Pic). */
    METHOD PUBLIC STATIC LOGICAL IsPicture(INPUT poSprite AS DominionSprite):
        RETURN STRING(poSprite) BEGINS "Pic".
    END METHOD.

    /* The cells of a sprite, Width times Height characters, unpacked: the tones are the digits 1 to 5. A CHARACTER holds no more than
       about 32000, so the biggest sprites (the zoomed landscape frames) must be read a band of rows at a time with CellRows. */
    METHOD PUBLIC STATIC CHARACTER Cells(INPUT poSprite AS DominionSprite):
        RETURN CellRows(poSprite, 0, Height(poSprite)).
    END METHOD.

    /* The cells of piRows rows of a sprite from row piFirst (the top row is 0). */
    METHOD PUBLIC STATIC CHARACTER CellRows(INPUT poSprite AS DominionSprite, INPUT piFirst AS INTEGER, INPUT piRows AS INTEGER):
        VAR CHARACTER packed = (IF IsPicture(poSprite) THEN DominionPackedPictures:Packed(poSprite) ELSE DominionPackedFrames:Packed(poSprite)).
        VAR CHARACTER cells = "".
        VAR CHARACTER symbol.
        VAR INTEGER pos = 1.
        VAR INTEGER total = LENGTH(packed).
        VAR INTEGER repeats.
        VAR INTEGER code.
        VAR INTEGER tone.
        VAR INTEGER passOver.
        VAR INTEGER wanted.
        VAR INTEGER passed.
        IF piFirst < 0 OR piRows < 1 OR piFirst + piRows > Height(poSprite) THEN
            UNDO, THROW NEW GridException(SUBSTITUTE("&1 has no rows &2 to &3", poSprite, piFirst, piFirst + piRows - 1)).
        passOver = piFirst * Width(poSprite).
        wanted = piRows * Width(poSprite).
        DO WHILE pos <= total AND wanted > 0:
            symbol = SUBSTRING(packed, pos, 1).
            pos = pos + 1.
            repeats = 0.
            DO WHILE pos <= total:
                code = ASC(SUBSTRING(packed, pos, 1)).
                IF code < 48 OR code > 57 THEN LEAVE.
                repeats = repeats * 10 + code - 48.
                pos = pos + 1.
            END.
            IF repeats = 0 THEN repeats = 1.
            passed = MINIMUM(repeats, passOver).
            passOver = passOver - passed.
            repeats = MINIMUM(repeats - passed, wanted).
            IF repeats = 0 THEN NEXT.
            wanted = wanted - repeats.
            tone = INDEX("%s", symbol).
            cells = cells + FILL((IF tone > 0 THEN STRING(tone) ELSE symbol), repeats).
        END.
        RETURN cells.
    END METHOD.

END CLASS.
''' % TONE_SYMBOLS
write('DominionArt.cls', A)

# ---------------------------------------------------------------- DominionGlyphs (the fonts of the design: font.py of the designer's generator)
font_ns = {}
exec(open(os.path.join(ROOT, 'docs', 'design', 'dominion-generator', 'font.py'), encoding='utf-8').read(), font_ns)
SMALL = font_ns['SMALL']
EXTRA = font_ns['EXTRA']
assert all(len(v.split(',')) == 5 and all(len(r) == 3 for r in v.split(',')) for v in SMALL.values())
assert all(len(v) == 7 and all(len(r) == 5 for r in v) for v in EXTRA.values())
small_chars = ''.join(SMALL.keys())
assert '"' not in small_chars and '~' not in small_chars and '{' not in small_chars


def abl_char(ch):
    return '"' + ch + '"'


G = HEADER + '''/* The two fonts of the Dominion design that the house font (PixelFont, 5 x 7 capitals, digits and - < > = ? . : ! + and the space) does
   not have: the small 3 x 5 font of the table card titles, the type words and the glance lines (advance 4 cells), and the six extra 5 x 7
   glyphs for the rules text (the slash, the comma, the apostrophe, the brackets and the percent sign). A glyph is rows of cells, "#" for a
   cell and "." for none, rows separated by "/", as PixelFont:Glyph gives them. Case does not matter. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionGlyphs FINAL:

    /* Width and height of a small glyph in cells, and the cells from the start of one to the start of the next. */
    METHOD PUBLIC STATIC INTEGER SmallWidth():
        RETURN 3.
    END METHOD.

    METHOD PUBLIC STATIC INTEGER SmallHeight():
        RETURN 5.
    END METHOD.

    METHOD PUBLIC STATIC INTEGER SmallAdvance():
        RETURN 4.
    END METHOD.

    /* True when the character has a small glyph of its own. */
    METHOD PUBLIC STATIC LOGICAL HasSmall(INPUT pcChar AS CHARACTER):
        RETURN pcChar <> ? AND LENGTH(pcChar) = 1 AND INDEX("%s", CAPS(pcChar)) > 0.
    END METHOD.

    /* The width in cells of a piece of small text (3 cells a letter and 1 between), 0 for no text. */
    METHOD PUBLIC STATIC INTEGER SmallTextWidth(INPUT pcText AS CHARACTER):
        IF pcText = ? OR pcText = "" THEN RETURN 0.
        RETURN LENGTH(pcText) * SmallAdvance() - 1.
    END METHOD.

    /* The small glyph of a character as 5 rows of 3 cells. A character with no glyph gives the glyph of ?. */
    METHOD PUBLIC STATIC CHARACTER Small(INPUT pcChar AS CHARACTER):
        CASE (IF HasSmall(pcChar) THEN CAPS(pcChar) ELSE "?"):
''' % small_chars
for ch, glyph in SMALL.items():
    G += '            WHEN %s THEN RETURN "%s".\n' % (abl_char(ch), glyph.replace(',', '/'))
G += '''            OTHERWISE UNDO, THROW NEW GridException("No small glyph for " + pcChar).
        END CASE.
    END METHOD.

    /* The 5 x 7 glyph of a character: the six extra glyphs of the design (/ , ' ( ) %), else the house font's. */
    METHOD PUBLIC STATIC CHARACTER Big(INPUT pcChar AS CHARACTER):
        CASE pcChar:
'''
for ch, glyph in EXTRA.items():
    G += '            WHEN %s THEN RETURN "%s".\n' % (abl_char(ch), '/'.join(glyph))
G += '''            OTHERWISE RETURN PixelFont:Glyph(pcChar).
        END CASE.
    END METHOD.

    /* True when the character has a 5 x 7 glyph of its own (the house font's or one of the six extra). */
    METHOD PUBLIC STATIC LOGICAL HasBig(INPUT pcChar AS CHARACTER):
        RETURN PixelFont:HasGlyph(pcChar) OR (pcChar <> ? AND LENGTH(pcChar) = 1 AND INDEX("%s", pcChar) > 0).
    END METHOD.

END CLASS.
''' % ''.join(EXTRA.keys())
write('DominionGlyphs.cls', G)

# ---------------------------------------------------------------- DominionBackdropData (section 8.1 of the design: the desk and its mats, 800 x 480)
BW, BH = 800, 480
MAT_SUPPLY = [(4, 4, 466, 192), (4, 196, 136, 182)]
MAT_YOU = (4, 380, 792, 96)


def desk_hash(a, b):
    return ((a * 73856093) ^ (b * 19349663)) & 0xffff


def desk_rows(mats):
    """The desk as BH rows of letters: A Desk, B Desk Grain, C Desk Dark, D Mat, E Mat Light, F Mat Stud."""
    g = [['A'] * BW for _ in range(BH)]
    for y in range(BH):
        x = -(desk_hash(y, 7) % 90)
        while x < BW:
            ln = 30 + desk_hash(x, y) % 120
            if desk_hash(y, x) % 3 == 0:
                for i in range(max(0, x), min(BW, x + ln)):
                    g[y][i] = 'B'
            elif desk_hash(y, x) % 11 == 0:
                for i in range(max(0, x), min(BW, x + ln // 3)):
                    g[y][i] = 'C'
            x += ln + 10
    for i in range(BW):
        g[0][i] = 'C'
        g[BH - 1][i] = 'C'
    if mats:
        for rects in (MAT_SUPPLY, [MAT_YOU]):
            inside = set()
            for (x, y, w, h) in rects:
                for j in range(y, y + h):
                    for i in range(x, x + w):
                        inside.add((i, j))
            for (i, j) in inside:
                g[j][i] = 'D'
            for (i, j) in inside:
                if (i - 1, j) not in inside or (i, j - 1) not in inside:
                    g[j][i] = 'E'
                elif (i + 1, j) not in inside or (i, j + 1) not in inside:
                    g[j][i] = 'C'
            for (i, j) in inside:
                edge3 = any((i + a, j + b) not in inside for a in (-3, 0, 3) for b in (-3, 0, 3))
                edge2 = any((i + a, j + b) not in inside for a in (-2, 0, 2) for b in (-2, 0, 2))
                if edge3 and not edge2 and (i + j) % 4 == 0:
                    g[j][i] = 'F'
    return [''.join(r) for r in g]


def rle(flat):
    out = []
    n = 0
    while n < len(flat):
        ch = flat[n]
        run = 1
        while n + run < len(flat) and flat[n + run] == ch:
            run += 1
        out.append(ch + (str(run) if run > 1 else ''))
        n += run
    return ''.join(out)


D = HEADER + '''/* The run length packed desk of the Dominion table: the walnut with its grain, and the leather mats of the supply and of the player's area
   (the title screen has the desk without them). A letter is a cell (A Desk, B Desk Grain, C Desk Dark, D Mat, E Mat Light, F Mat Stud)
   followed by how many in a row, when that is more than one, counted along the rows, one after the other. DominionBackdrop unpacks it. */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionBackdropData FINAL:

    /* The packed desk, with the mats of the table or without them. */
    METHOD PUBLIC STATIC CHARACTER Packed(INPUT plMats AS LOGICAL):
        VAR CHARACTER packed = "".
'''
for mats in (True, False):
    data = rle(''.join(desk_rows(mats)))
    D += '        IF %s THEN\n        DO:\n' % ('plMats' if mats else 'NOT plMats')
    for k in range(0, len(data), 20000):
        D += '            packed = packed + "%s".\n' % data[k:k + 20000]
    D += '        END.\n'
D += '''        RETURN packed.
    END METHOD.

END CLASS.
'''
write('DominionBackdropData.cls', D)

raw_cells = sum(sp[1] * sp[2] for sp in sprites)
packed_cells = sum(len(pack(sp[5])) for sp in sprites)
print('%d tone rows, %d colours (%d fixed extras), %d sprites, %d cells packed into %d characters' % (
    len(rows), len(tints), len(extra), len(sprites), raw_cells, packed_cells))
