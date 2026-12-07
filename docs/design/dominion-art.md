# Dominion: art and screen design, "Woodcut and Walnut"

Designer's answer to `dominion-art-brief.md`. Everything here is meant to be pasted into code with no further decisions. Section 13 lists the decisions I made for you, the brief's ambiguities, my own critique and what I would do next.

**The idea in one line.** The game is played on a dark walnut writing desk under a lamp. The cards are hand coloured woodcut prints on cream rag paper: a thick ink keyline, flat colour with one bevel of light, a little hatching, and a coloured frame that tells the card's type by its colour, its corners, the ends of its type band and the pattern in its foot. Leather mats on the desk mark the supply and your area; walnut panels with brass edges hold the players, the counters and the log.

Every picture, frame, icon, face and font choice here is my own. The brief's rule is kept: nothing traces or echoes the published game's illustrations, frames, layout of the card face, logo, typeface or colours. The card names are the working names from the brief. The game's name on the title screen is drawn from a text constant (section 6.5); the preview shows my suggestion, **HEARTHOLD**, so the owner can swap it for the final name in one place.

Previews (made by the generator from the data in this file, so the pictures and the text cannot disagree):

- `dominion-preview.png` (2x): your turn, action phase: Village and Smithy played, 7 cards in hand (Militia and Market playable and glowing, the treasures dimmed), the Smithy pile hovered and its zoom card in the right zoom spot, Market low (2), Council Room empty, 4 players.
- `dominion-preview-choice.png` (2x): a pick from hand dialog (Cellar): the table dimmed, the dialog over the status bar and play area, 2 cards picked and raised, a hand card hovered.
- `dominion-preview-opponent.png` (2x): Rich's turn, buy phase, Rich viewed: Rich's play area, face down hand, deck and discard in the seat colour, the log, your buttons disabled and the way back to your hand.
- `dominion-preview-details.png` (2x): the CARDS IN SUPPLY screen, the 10 kingdom cards as zoom cards, a two type card and a 6 line rules text.
- `dominion-preview-title.png` (2x): the title, part way through the deal (four cards landed, the fifth flipping).
- `dominion-preview-end.png` (2x): the end screen with the breakdown, the winner's crown and confetti.
- `dominion-screens.png` (1x): setup, pick from supply (Workshop), choose an option, react (Moat against Militia), discard down to 3, the pile viewer (trash), help, paused.
- `dominion-states.png` (2x): every state of a card in hand and a pile, the stacks, the five backs, buttons in 4 states (normal and primary), phase chips, counters, plates in 4 states, badges, marks, the hint line in its three moods, the six frame types side by side.
- `dominion-effects.png` (2x): the key frames of the ten effects of section 10.
- `dominion-pictures.png` (3x): the 17 card pictures, zoom size above, table size below.
- `dominion-sprites.png` (4x): every small sprite in this file and the six table frames.
- `dominion-colour-check.png` (half size): the table and the details screen as drawn, through deuteranopia, protanopia and tritanopia, and in grey scale.

## 0. Read this first

- **The canvas is 800 x 480**, not 640 x 400 (the brief allows up to 960 x 600). Shown at **2x (1600 x 960)**, it fits a 1920 x 1080 screen with the window frame and the task bar, so the usual desktop sees it at 2x, where 5 x 7 text is 14 screen pixels tall. At 640 x 400 the 4 player table with 56 x 80 cards does not fit: the 7 fixed piles in two columns need 4 rows (368 px) and the hand, the play area and the status bar need another 260. At 960 x 600 it would only fit a 1080 screen at 1x, which halves the size of every letter. 800 x 480 is the largest canvas that still shows at 2x on a 1080 screen. The painter takes the size from `DominionLook` (W 800, H 480), as the plan says.
- **Direct colour PixelCanvas**, as Space Invaders, Moonpatch, Skylark, Cuber and Football Manager.
- **Sprite format**: the tone format of `snake-art.md`. `.` is transparent, `1` to `5` are the tones of the sprite's colour row (1 highlight, 2 light, 3 base, 4 shade, 5 edge), letters are fixed colours given in each legend. No legend has more than 16 colours. The card frames use the type's row; the backs use a seat's row; the 34 card pictures share one **picture palette of 24 colours** (section 2.3).
- **Origin**: every sprite is placed by its **top left corner** unless its heading gives another origin (the cursor's origin is the finger tip). Every position in section 8 is the top left corner of the thing.
- **Draw order** (back to front): the backdrop (baked once), the mats, panels, pile stack edges, card shadows, cards, card state rings and marks, count badges, text, the dim checker of a dialog, the dialog, the zoom card, the particles, the cursor.
- **Text is drawn after the pictures** (the plan: no text inside a batch), so every card is drawn as frame and picture first, then its title, cost and glance line.
- **Time** is in milliseconds. Every duration is multiplied by the animation setting (FULL 1, SHORT 0.5, OFF 0: the end state at once).
- **No em dashes, no blending.** Every colour below is a flat value; a shadow, a dim or a glow is a 50 percent checker or a ring of extra pixels.

## 1. Art direction and the style guide

### 1.1 The look: Woodcut and Walnut

A merchant's desk at night. The **desk** is near black walnut with long faint grain, the **mats** are dark oxblood leather with a tooled row of brass studs, the **panels** are walnut with a 1 px brass light on their top and left. Against that dark, the **cards are the only bright, warm, saturated things**: cream paper plates, ochre, madder, woad, steel, verdigris and mire frames, and pictures in a storybook woodcut style (bold silhouettes, a black keyline, flat colour, one bevel of light from the top left, a few hatching lines in the large pictures). The **lamp light** (Lit row, a warm yellow) is the one colour of interaction: what you may do now glows with it, the current player is ringed with it, the main button is lit with it. Nothing else on the screen uses that yellow.

It is a sibling of the others (dark ground, chunky pixels, the 5 x 7 house font, a lit edge on what you can touch) but its own thing: warm brown black instead of navy (Lantern Glass, Cookoff), no neon (Space Invaders), no green baize (Chalk and Floodlights), and paper and ink rather than glass.

### 1.2 The hierarchy (what the eye meets first)

- **1. Your hand and the coin count.** The hand is the biggest row of bright cards on the brightest mat at the bottom; playable cards are raised 4 px and ringed in lamp light. The coin count is the only 2x number in lamp yellow on the status bar.
- **2. The supply.** Bright cards on a mat, every count in a black badge with a brass rim, every cost in a gold coin on the cream price strip.
- **3. The other players.** Walnut plates, dim text, small faces; only the current player's plate is ringed in lamp light.
- **4. The log.** Dim text in a panel; only the newest line is full brightness.

### 1.3 The style guide (one system, followed everywhere)

| Rule | Value |
|---|---|
| Light | from the top left, for every card, button, panel, coin and picture: the top and left edge one tone lighter, the bottom and right edge one tone darker |
| Outline | a 1 px Ink (`2A1A1C`) keyline round every card, picture window, plate, button, badge, icon and sprite; panels have Ink outside and a 1 px Panel 1 light inside |
| Shadow | one rule: 1 px of Dim Shadow (`0E0A0B`) along the bottom and right, starting 2 px in (cards, piles, buttons); a lifted card keeps its shadow where it was (half its lift lower), so lifting reads as height; a floating thing (zoom, dialog) has a 50 percent checker of Desk Dark 4 px right and down |
| Corners | square for panels, buttons, badges and chips; card corners carry the type (round, cut, square, bitten, section 4.2); card backs are rounded by 2 px |
| Spacing | a 4 px grid: every position in section 8 is a multiple of 4; the only gaps are 4, 8 and 16 (cards in the supply: 8 between slots; panels: 8 from each other; text: 8 from a panel edge, 4 from a plate edge) |
| Type sizes | 5 x 7 at 1x: rules text, the log, labels, hints, buttons. 5 x 7 at 2x: headings, the counters' numbers, scores, banner titles. 5 x 7 at 3x: the title and the one big number of a screen (the pick count, a final score). 3 x 5 at 1x: table card titles, type words and glance lines, panel titles, small labels. 3 x 5 at 2x: zoom card titles. Nothing else |
| Baseline | text sits on the 4 px grid by its top row; numbers in columns are right aligned on a stated x |
| Colour of meaning | lamp yellow (Lit) = you may act; red (Danger, Text Warn) = cannot or an attack; green (Text Good) = something gained; gold = coins, only coins; madder red shield = victory points, only points |

### 1.4 What is the same on purpose

- **Every coin is the same gold**: the cost badge, the coin counter, the coin token and the coin type icon's card frame use the Treasure row (`DDA43A` base). Nothing else is that gold except the treasure frame.
- **Every victory point is the same madder shield** (`vp` sprite, Victory row).
- **Lamp light means "you may"**: the playable ring, an affordable pile, the current turn, the lit phase chip, the primary button, the selected tick. It is never used for decoration.
- **A seat colour is a player everywhere**: the plate strip, the card back of their deck and hand, the log bullet, the banner of their turn and the ribbon of their viewed area. The four seat colours (lapis, rust, moss, plum) are not type colours.
- **Shape tells type before colour does** (section 4.2): corners, band ends, foot pattern and a 7 x 7 icon.

## 2. The palette

**126 distinct colours** (tone rows, single colours and the 24 picture colours). Some names share a value on purpose and say so.

### 2.1 Tone rows

All set by hand. 1 highlight, 2 light, 3 base, 4 shade, 5 edge.

| Row | 1 | 2 | 3 | 4 | 5 | Used for |
|---|---|---|---|---|---|---|
| Treasure | `FFF0B8` | `F5CD6A` | `DDA43A` | `A26C24` | `5E3A16` | treasure frame: ochre gold (every coin in the game is this gold) |
| Victory | `F7C6BC` | `E07F76` | `BF4A4E` | `86303A` | `4A1A22` | victory frame: madder red |
| Action | `DCE6EE` | `A9BED3` | `7392B4` | `4F6789` | `2B3A52` | action frame: woad blue |
| Attack | `D9C9CC` | `A6939A` | `76666F` | `50434C` | `2C2329` | attack frame: blade steel (Action - Attack cards use this frame) |
| Reaction | `CDEFD9` | `8FD2B2` | `4FA88A` | `347460` | `1A4036` | reaction frame: verdigris (Action - Reaction cards use this frame) |
| Curse | `E6E0B0` | `BDB476` | `8F8648` | `625A2E` | `35301A` | curse frame: mire olive |
| Back | `C9B9A0` | `8F7A62` | `5E4A3C` | `3F3029` | `231A18` | the supply card back and the empty slot outline |
| Seat 1 | `CFE0F6` | `8DB2E4` | `4E7FC8` | `35588F` | `1D3050` | seat 1, the human: lapis (plate strip, card back, banner) |
| Seat 2 | `F8D2C0` | `EC9A78` | `D2643E` | `93432B` | `4E2418` | seat 2: rust |
| Seat 3 | `DDF0C6` | `AED58A` | `76AE4E` | `4F7A33` | `29401B` | seat 3: moss |
| Seat 4 | `EAD3F0` | `C79CD6` | `9A62AE` | `6B4279` | `3A2343` | seat 4: plum |
| Brass | `FFF1C9` | `F0D08A` | `C99C52` | `8C6733` | `4A3418` | panel borders, the coin badge rim, tooled leather studs |
| Panel | `5A4440` | `46332F` | `362726` | `281C1C` | `1A1213` | panels and plates: dark walnut |
| Button | `F4E8CB` | `E2CFA4` | `C7AE7C` | `8E7650` | `4A3A26` | buttons: a paper face with a brass shade |
| Lit | `FFFBE0` | `FFEB9A` | `FFD15C` | `D69A2C` | `7A4E14` | the lamp light: playable glow, current turn, the lit phase, the selected tick |

### 2.2 Single colours

**Table**

| Name | Hex | Used for |
|---|---|---|
| Desk Dark | `160F11` | the canvas edge and the deep shadow under cards |
| Desk | `21171A` | the walnut desk, the backdrop |
| Desk Grain | `2A1D20` | the long grain streaks of the desk |
| Mat | `33211F` | the leather mats (supply, your area); tooled border inside them |
| Mat Light | `3E2925` | the mat's top edge and the zone labels' plate |
| Mat Stud | `6E4E34` | the tooled dot border of a mat |
| Slot | `6B4D45` | the empty pile outline (dashes) and a placeholder card |
| Dim Shadow | `0E0A0B` | card shadow (1 px offset, 2 rows below) |

**Ink and paper**

| Name | Hex | Used for |
|---|---|---|
| Ink | `2A1A1C` | the keyline round every card, plate and picture; text on paper |
| Paper | `F4E8CB` | the title plate, the price strip, the rules area |
| Paper Light | `FFF8E6` | the plate bevel, top and left |
| Paper Shade | `D9C9A3` | the plate bevel, bottom and right |
| Rule | `B9A57E` | a hairline rule on paper (between rules text paragraphs) |

**Text**

| Name | Hex | Used for |
|---|---|---|
| Text | `F2E6C8` | normal text on dark |
| Text Dim | `AE9C88` | labels, the log's older lines, counts of other players |
| Text Hi | `FFD15C` | highlighted text, numbers that matter (coins), the hint verb |
| Text Warn | `FF7A59` | the cannot reason, a negative score, an attack in the log |
| Text Good | `A8DA86` | a gain in the log, a positive change |
| Text Ink | `2A1A1C` | text on paper and on buttons |

**Marks**

| Name | Hex | Used for |
|---|---|---|
| Coin | `DDA43A` | the coin face (= Treasure 3) |
| Coin Light | `FFF0B8` | the coin glint (= Treasure 1) |
| Coin Edge | `5E3A16` | the coin rim (= Treasure 5) |
| VP | `BF4A4E` | the victory point shield (= Victory 3) |
| Badge | `1E1416` | the count badge plate |
| Badge Rim | `C99C52` | the count badge rim (= Brass 3) |
| Lock | `A6939A` | the padlock on a too expensive pile |
| Glow | `FFD15C` | the playable ring (= Lit 3) |
| Glow Dim | `8A6420` | the outer dotted ring of the playable glow |
| Select | `FFFBE0` | the selected ring (= Lit 1) |
| Hover | `F2E6C8` | the hover ring |
| Danger | `E0533F` | the cannot flash border, a trashed card's crumbs |
| Confetti 1 | `FFD15C` | winner confetti |
| Confetti 2 | `E07F76` | winner confetti |
| Confetti 3 | `8FD2B2` | winner confetti |
| Confetti 4 | `A9BED3` | winner confetti |

**Faces**

| Name | Hex | Used for |
|---|---|---|
| Skin 1 | `F2C9A0` | skin, light |
| Skin 2 | `D9A070` | skin, shade |
| Skin 3 | `A8704A` | skin, deep |
| Skin 4 | `B07A52` | skin, second tone |
| Skin 5 | `7E5234` | skin, second tone shade |
| Hair 1 | `5A3A24` | hair, brown |
| Hair 2 | `C9C2B4` | hair, grey |
| Hair 3 | `D98A3A` | hair, ginger |
| Hair 4 | `2E2226` | hair, black |
| Eye | `1E1416` | eyes |
| Cheek | `E8907A` | cheeks |
| White | `FFF8E6` | eye whites, glints |

Text on a seat banner: Seat 1 Paper, Seat 2 Paper, Seat 3 Ink, Seat 4 Paper.

### 2.3 The picture palette (shared by all card pictures)

Each picture material uses three of these as light, base and shade (wood H I J, stone K L M, gold N O P, copper Q R J, red Q S T, water U V W, leaf E F G, silver B K L). Ink `A` is the keyline.

| Letter | Name | Hex |
|---|---|---|
| `A` | Ink | `2A1A1C` |
| `B` | Paper | `F4E8CB` |
| `C` | Sky | `C9DDD8` |
| `D` | Far | `9EC0C2` |
| `E` | Leaf Light | `B5C46A` |
| `F` | Leaf | `7C9A43` |
| `G` | Leaf Dark | `46612D` |
| `H` | Wood Light | `DDA466` |
| `I` | Wood | `B06E3E` |
| `J` | Wood Dark | `6E4028` |
| `K` | Stone Light | `D6CFC0` |
| `L` | Stone | `A39A8C` |
| `M` | Stone Dark | `6A625C` |
| `N` | Gold Light | `FFE69A` |
| `O` | Gold | `E8AE3E` |
| `P` | Gold Dark | `A8692A` |
| `Q` | Copper Light | `F0A27A` |
| `R` | Copper | `C46A3E` |
| `S` | Red | `D65A4C` |
| `T` | Red Dark | `8E3238` |
| `U` | Water Light | `8EC3D8` |
| `V` | Water | `4F86B2` |
| `W` | Water Dark | `2F527A` |
| `X` | Dusk | `3E2F38` |

## 3. The fonts

**5 x 7**: the house PixelFont, plus the extra glyphs Football Manager already added (`/ , ' ( ) %`). No new 5 x 7 glyphs are needed. Advance 6 px a letter at 1x.

**3 x 5**: the small font Football Manager added (capitals, digits, `- + . : / %`, space), advance 4 px, plus these new glyphs for this game. A table card title of 12 letters is 47 px, inside the 50 px plate.

```
>  #..  .#.  ..#  .#.  #..
<  ..#  .#.  #..  .#.  ..#
,  ...  ...  ...  .#.  #..
'  .#.  .#.  ...  ...  ...
(  .#.  #..  #..  #..  .#.
)  .#.  ..#  ..#  ..#  .#.
!  .#.  .#.  .#.  ...  .#.
?  ##.  ..#  .#.  ...  .#.
```

Rows are top to bottom, `#` is a lit pixel. **No lower case font**: at 2x display the 5 x 7 capitals at 1x read well in 6 short lines, and one more font is one more thing to keep in step. The 3 x 5 font at 2x (each pixel a 2 x 2 block) gives the zoom card titles (8 px a letter, 12 letters in 94 px).

## 4. The cards

### 4.1 Geometry of the two sizes

The zoom card is not a 2x of the table card: it is the same design laid out at its own size, so both sizes are pixel exact. Positions are from the card's top left.

| Part | Table card 56 x 80 | Zoom card 128 x 176 |
|---|---|---|
| Keyline | row 0, row 79, column 0, column 55 | row 0, row 175, column 0, column 127 |
| Frame bevel | 1 px: tone 2 on the top and left, tone 4 on the bottom and right, tone 3 between | 2 px: tone 1 then 2 on the top and left, tone 4 on the bottom and right |
| Title plate | (3, 3) 50 x 10, Paper; title 3 x 5 Ink, centred, row 6 | (5, 5) 118 x 18; cost coin `cost_16` at (7, 6), digit 5 x 7 Ink at (12, 11); title 3 x 5 at 2x Ink, centred in x 26 to 120, row 9 |
| Picture window | (4, 14) 48 x 28, Ink line round it | (8, 26) 112 x 72, Ink line round it |
| Price strip / rules | (3, 45) 50 x 16, Paper; cost coin `cost_13` at (5, 47), digit 3 x 5 Ink at (10, 51); the glance line in x 20 to 51 (section 4.5) | (5, 101) 118 x 56, Paper; 6 lines of 5 x 7 Ink, centred, first line row 104, pitch 9 (2 px between lines); 18 letters a line |
| Type band | (3, 63) 50 x 10; the frame type's icon and word (3 x 5), centred, icon at row 64, word at row 66 | (5, 159) 118 x 12; every type's icon (9 px apart) and the full type line (5 x 7, `ACTION-ATTACK`), centred, icons at row 161, text at row 162 |
| Foot | (1, 73) 54 x 6: the type's pattern | (1, 172) 126 x 3: the type's pattern |

Plates have a Paper Light top and left, a Paper Shade bottom and right, and a tone 5 cut line round them (tone 4 on their bottom and right) so they sit into the frame. The type word is **Ink** on the light bands (Treasure, Action, Reaction, Curse) and **Paper with a tone 5 shadow 1 px down right** on the dark ones (Victory, Attack).

**Victory and curse zoom cards** put the points in the rules area: the number at 3x Ink and the `vp` shield, centred, row 108; the line "6 VICTORY POINTS." at row 138. **Treasure zoom cards** show `cost_16` and the value at 3x, row 106, and "WORTH 2 COINS." at row 138. A hairline of Rule (`B9A57E`), 48 px long and centred, goes in the empty line between the plus lines and the rest of a rules text.

### 4.2 Types: told apart without colour

| Type | Row | Corners | Band ends | Foot | Icon |
|---|---|---|---|---|---|
| Treasure | Treasure | round | round | beads | coin |
| Victory | Victory | chamfer | swallow | laurel | banner |
| Action | Action | square | flat | plain | scroll |
| Attack | Attack | square | saw | saw | sword |
| Reaction | Reaction | round | point | wave | shield |
| Curse | Curse | bite | rag | crack | skull |

A card with two types takes the frame of the more specific one: **Attack and Reaction over Action** (Militia has the Attack frame, Moat the Reaction frame). The table band shows that type's icon and word only; the zoom band shows every icon and the full line. In grey scale the frames still differ by lightness: Treasure lightest, then Reaction, Action, Curse, Victory, Attack darkest (see the colour check).

### 4.3 Frames (tone grids)

Each frame is drawn in its type's row. The picture is drawn into the window (`.` inside the Ink line) after the frame.

#### frame_treasure_table (56 x 80)

The Treasure frame, table size: round corners, a milled edge of beads in the foot, round band ends.

Legend: `12345` tones 1 to 5 of the card type's row (section 2.1); `A` Ink `2A1A1C`; `B` Paper `F4E8CB`; `C` Paper Shade `D9C9A3`; `D` Paper Light `FFF8E6`; `.` left out (the picture window and the cut corners).

```
.AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA.
A222222222222222222222222222222222222222222222222222224A
A255555555555555555555555555555555555555555555555555554A
A25DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDB44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25BCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC44A
A24AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA44A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA34A
A233333333333333333333333333333333333333333333333333334A
A255555555555555555555555555555555555555555555555555554A
A25DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDB44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25BCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC44A
A244444444444444444444444444444444444444444444444444444A
A2AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA4A
A235522222222222222222222222222222222222222222222225534A
A235333333333333333333333333333333333333333333333333534A
A232333333333333333333333333333333333333333333333333434A
A232333333333333333333333333333333333333333333333333434A
A232333333333333333333333333333333333333333333333333434A
A232333333333333333333333333333333333333333333333333434A
A232333333333333333333333333333333333333333333333333434A
A232333333333333333333333333333333333333333333333333434A
A235333333333333333333333333333333333333333333333333534A
A235544444444444444444444444444444444444444444444445534A
A2AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA4A
A233333333333333333333333333333333333333333333333333334A
A211331133113311331133113311331133113311331133113311331A
A244334433443344334433443344334433443344334433443344334A
A233333333333333333333333333333333333333333333333333334A
A444444444444444444444444444444444444444444444444444444A
.AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA.
```

#### frame_victory_table (56 x 80)

The Victory frame, table size: cut corners, a swallowtail notch at each band end, a row of laurel leaves in the foot.

Legend: `12345` tones 1 to 5 of the card type's row (section 2.1); `A` Ink `2A1A1C`; `B` Paper `F4E8CB`; `C` Paper Shade `D9C9A3`; `D` Paper Light `FFF8E6`; `.` left out (the picture window and the cut corners).

```
...AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA...
..A22222222222222222222222222222222222222222222222222A..
.A5555555555555555555555555555555555555555555555555555A.
A25DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDB44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25BCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC44A
A24AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA44A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA34A
A233333333333333333333333333333333333333333333333333334A
A255555555555555555555555555555555555555555555555555554A
A25DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDB44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25BCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC44A
A244444444444444444444444444444444444444444444444444444A
A2AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA4A
A232222222222222222222222222222222222222222222222222434A
A232333333333333333333333333333333333333333333333333434A
A232333333333333333333333333333333333333333333333333434A
A235333333333333333333333333333333333333333333333333534A
A235553333333333333333333333333333333333333333333355534A
A235553333333333333333333333333333333333333333333355534A
A235333333333333333333333333333333333333333333333333534A
A232333333333333333333333333333333333333333333333333434A
A232333333333333333333333333333333333333333333333333434A
A232444444444444444444444444444444444444444444444444434A
A2AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA4A
A233333333333333333333333333333333333333333333333333334A
A222333322333322333322333322333322333322333322333322334A
A444433444433444433444433444433444433444433444433444434A
.A3444333444333444333444333444333444333444333444333444A.
..A44444444444444444444444444444444444444444444444444A..
...AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA...
```

#### frame_action_table (56 x 80)

The Action frame, table size: square corners, flat band ends, a plain foot.

Legend: `12345` tones 1 to 5 of the card type's row (section 2.1); `A` Ink `2A1A1C`; `B` Paper `F4E8CB`; `C` Paper Shade `D9C9A3`; `D` Paper Light `FFF8E6`; `.` left out (the picture window and the cut corners).

```
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
A222222222222222222222222222222222222222222222222222224A
A255555555555555555555555555555555555555555555555555554A
A25DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDB44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25BCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC44A
A24AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA44A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA34A
A233333333333333333333333333333333333333333333333333334A
A255555555555555555555555555555555555555555555555555554A
A25DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDB44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25BCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC44A
A244444444444444444444444444444444444444444444444444444A
A2AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA4A
A232222222222222222222222222222222222222222222222222434A
A232333333333333333333333333333333333333333333333333434A
A232333333333333333333333333333333333333333333333333434A
A232333333333333333333333333333333333333333333333333434A
A232333333333333333333333333333333333333333333333333434A
A232333333333333333333333333333333333333333333333333434A
A232333333333333333333333333333333333333333333333333434A
A232333333333333333333333333333333333333333333333333434A
A232333333333333333333333333333333333333333333333333434A
A232444444444444444444444444444444444444444444444444434A
A2AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA4A
A233333333333333333333333333333333333333333333333333334A
A233333333333333333333333333333333333333333333333333334A
A233333333333333333333333333333333333333333333333333334A
A233333333333333333333333333333333333333333333333333334A
A444444444444444444444444444444444444444444444444444444A
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
```

#### frame_attack_table (56 x 80)

The Attack frame, table size: square corners, a saw tooth foot, notched band ends.

Legend: `12345` tones 1 to 5 of the card type's row (section 2.1); `A` Ink `2A1A1C`; `B` Paper `F4E8CB`; `C` Paper Shade `D9C9A3`; `D` Paper Light `FFF8E6`; `.` left out (the picture window and the cut corners).

```
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
A222222222222222222222222222222222222222222222222222224A
A255555555555555555555555555555555555555555555555555554A
A25DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDB44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25BCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC44A
A24AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA44A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA34A
A233333333333333333333333333333333333333333333333333334A
A255555555555555555555555555555555555555555555555555554A
A25DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDB44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25BCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC44A
A244444444444444444444444444444444444444444444444444444A
A2AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA4A
A235522222222222222222222222222222222222222222222225534A
A235533333333333333333333333333333333333333333333335534A
A232333333333333333333333333333333333333333333333333434A
A232333333333333333333333333333333333333333333333333434A
A235533333333333333333333333333333333333333333333335534A
A235533333333333333333333333333333333333333333333335534A
A232333333333333333333333333333333333333333333333333434A
A232333333333333333333333333333333333333333333333333434A
A235533333333333333333333333333333333333333333333335534A
A235544444444444444444444444444444444444444444444445534A
A2AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA4A
A233333333333333333333333333333333333333333333333333334A
A235333533353335333533353335333533353335333533353335334A
A255535553555355535553555355535553555355535553555355535A
A555555555555555555555555555555555555555555555555555555A
A555555555555555555555555555555555555555555555555555555A
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
```

#### frame_reaction_table (56 x 80)

The Reaction frame, table size: round corners, pointed band ends, a wave in the foot.

Legend: `12345` tones 1 to 5 of the card type's row (section 2.1); `A` Ink `2A1A1C`; `B` Paper `F4E8CB`; `C` Paper Shade `D9C9A3`; `D` Paper Light `FFF8E6`; `.` left out (the picture window and the cut corners).

```
.AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA.
A222222222222222222222222222222222222222222222222222224A
A255555555555555555555555555555555555555555555555555554A
A25DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDB44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25BCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC44A
A24AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA44A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA34A
A233333333333333333333333333333333333333333333333333334A
A255555555555555555555555555555555555555555555555555554A
A25DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDB44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25BCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC44A
A244444444444444444444444444444444444444444444444444444A
A2AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA4A
A235522222222222222222222222222222222222222222222225534A
A235533333333333333333333333333333333333333333333335534A
A235333333333333333333333333333333333333333333333333534A
A232333333333333333333333333333333333333333333333333434A
A232333333333333333333333333333333333333333333333333434A
A232333333333333333333333333333333333333333333333333434A
A232333333333333333333333333333333333333333333333333434A
A235333333333333333333333333333333333333333333333333534A
A235533333333333333333333333333333333333333333333335534A
A235544444444444444444444444444444444444444444444445534A
A2AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA4A
A233333333333333333333333333333333333333333333333333334A
A443333443333443333443333443333443333443333443333443334A
A234334334334334334334334334334334334334334334334334334A
A233443333443333443333443333443333443333443333443333444A
A444444444444444444444444444444444444444444444444444444A
.AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA.
```

#### frame_curse_table (56 x 80)

The Curse frame, table size: bitten corners, ragged band ends, a crack in the foot.

Legend: `12345` tones 1 to 5 of the card type's row (section 2.1); `A` Ink `2A1A1C`; `B` Paper `F4E8CB`; `C` Paper Shade `D9C9A3`; `D` Paper Light `FFF8E6`; `.` left out (the picture window and the cut corners).

```
...AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA...
..A22222222222222222222222222222222222222222222222222A..
..A55555555555555555555555555555555555555555555555555A..
.A5DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDB4A.
.A5DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4A.
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25BCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC44A
A24AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA44A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23A................................................A34A
A23AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA34A
A233333333333333333333333333333333333333333333333333334A
A255555555555555555555555555555555555555555555555555554A
A25DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDB44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC44A
A25BCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC44A
A244444444444444444444444444444444444444444444444444444A
A2AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA4A
A235222222222222222222222222222222222222222222222222534A
A232533333333333333333333333333333333333333333333335434A
A235333333333333333333333333333333333333333333333333534A
A232533333333333333333333333333333333333333333333335434A
A232333333333333333333333333333333333333333333333333434A
A235333333333333333333333333333333333333333333333333534A
A232533333333333333333333333333333333333333333333335434A
A235333333333333333333333333333333333333333333333333534A
A232533333333333333333333333333333333333333333333335434A
A232444444444444444444444444444444444444444444444444434A
A2AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA4A
A233333333333333333333333333333333333333355333333333334A
.A3333355533333333333333333333333333335553355533333333A.
.A3333333355355555553333333355555533553333333355533333A.
..A33333333353333333555333553333335533333333333335333A..
..A44444444444444444444555444444444444444444444444444A..
...AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA...
```

#### frame_treasure_zoom (128 x 176)

The Treasure frame, zoom size.

Legend: `12345` tones 1 to 5 of the card type's row (section 2.1); `A` Ink `2A1A1C`; `B` Paper `F4E8CB`; `C` Paper Shade `D9C9A3`; `D` Paper Light `FFF8E6`; `.` left out (the picture window and the cut corners).

```
....AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA....
..AA111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111AA..
.A2222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222224A.
.A2333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333334A.
A123555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555344A
A1235DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDB4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235BCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC4344A
A123444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444344A
A123333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333344A
A123333AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA333344A
A123333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333344A
A123555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555344A
A1235DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDB4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235BCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC4344A
A123444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444344A
A123AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA344A
A123355522222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222225553344A
A123355222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222553344A
A123353333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333353344A
A123323333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333343344A
A123323333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333343344A
A123323333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333343344A
A123323333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333343344A
A123323333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333343344A
A123323333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333343344A
A123353333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333353344A
A123355333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333553344A
A123355544444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444445553344A
A123AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA344A
.A1113333311133333111333331113333311133333111333331113333311133333111333331113333311133333111333331113333311133333111333331114A.
.A4444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444A.
..AA444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444AA..
....AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA....
```

#### frame_victory_zoom (128 x 176)

The Victory frame, zoom size.

Legend: `12345` tones 1 to 5 of the card type's row (section 2.1); `A` Ink `2A1A1C`; `B` Paper `F4E8CB`; `C` Paper Shade `D9C9A3`; `D` Paper Light `FFF8E6`; `.` left out (the picture window and the cut corners).

```
......AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA......
.....A11111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111A.....
....A2222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222A....
...A333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333A...
..A35555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555553A..
.A235DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDB434A.
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235BCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC4344A
A123444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444344A
A123333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333344A
A123333AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA333344A
A123333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333344A
A123555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555344A
A1235DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDB4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235BCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC4344A
A123444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444344A
A123AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA344A
A123322222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222243344A
A123322222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222243344A
A123323333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333343344A
A123353333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333353344A
A123355533333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333335553344A
A123355555333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333555553344A
A123355555333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333555553344A
A123355533333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333335553344A
A123353333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333353344A
A123323333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333343344A
A123323333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333343344A
.A2332444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444334A.
..A3AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA3A..
...A222333333332222333333332222333333332222333333332222333333332222333333332222333333332222333333332222333333332222333333332A...
....A4444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444A....
.....A44444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444A.....
......AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA......
```

#### frame_action_zoom (128 x 176)

The Action frame, zoom size.

Legend: `12345` tones 1 to 5 of the card type's row (section 2.1); `A` Ink `2A1A1C`; `B` Paper `F4E8CB`; `C` Paper Shade `D9C9A3`; `D` Paper Light `FFF8E6`; `.` left out (the picture window and the cut corners).

```
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
A111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111144A
A122222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222244A
A123333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333344A
A123555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555344A
A1235DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDB4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235BCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC4344A
A123444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444344A
A123333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333344A
A123333AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA333344A
A123333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333344A
A123555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555344A
A1235DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDB4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235BCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC4344A
A123444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444344A
A123AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA344A
A123322222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222243344A
A123322222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222243344A
A123323333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333343344A
A123323333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333343344A
A123323333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333343344A
A123323333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333343344A
A123323333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333343344A
A123323333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333343344A
A123323333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333343344A
A123323333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333343344A
A123323333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333343344A
A123324444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444443344A
A123AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA344A
A123333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333344A
A444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444A
A444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444A
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
```

#### frame_attack_zoom (128 x 176)

The Attack frame, zoom size.

Legend: `12345` tones 1 to 5 of the card type's row (section 2.1); `A` Ink `2A1A1C`; `B` Paper `F4E8CB`; `C` Paper Shade `D9C9A3`; `D` Paper Light `FFF8E6`; `.` left out (the picture window and the cut corners).

```
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
A111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111144A
A122222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222244A
A123333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333344A
A123555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555344A
A1235DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDB4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235BCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC4344A
A123444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444344A
A123333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333344A
A123333AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA333344A
A123333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333344A
A123555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555344A
A1235DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDB4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235BCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC4344A
A123444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444344A
A123AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA344A
A123355552222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222255553344A
A123355552222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222255553344A
A123355553333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333355553344A
A123323333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333343344A
A123323333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333343344A
A123323333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333343344A
A123355553333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333355553344A
A123355553333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333355553344A
A123355553333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333355553344A
A123323333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333343344A
A123323333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333343344A
A123324444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444443344A
A123AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA344A
A555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555A
A555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555A
A555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555A
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
```

#### frame_reaction_zoom (128 x 176)

The Reaction frame, zoom size.

Legend: `12345` tones 1 to 5 of the card type's row (section 2.1); `A` Ink `2A1A1C`; `B` Paper `F4E8CB`; `C` Paper Shade `D9C9A3`; `D` Paper Light `FFF8E6`; `.` left out (the picture window and the cut corners).

```
....AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA....
..AA111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111AA..
.A2222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222224A.
.A2333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333334A.
A123555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555344A
A1235DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDB4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235BCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC4344A
A123444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444344A
A123333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333344A
A123333AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA333344A
A123333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333344A
A123555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555344A
A1235DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDB4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235BCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC4344A
A123444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444344A
A123AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA344A
A123355552222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222255553344A
A123355522222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222225553344A
A123355333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333553344A
A123355333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333553344A
A123353333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333353344A
A123323333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333343344A
A123323333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333343344A
A123353333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333353344A
A123355333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333553344A
A123355333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333553344A
A123355533333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333335553344A
A123355554444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444455553344A
A123AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA344A
.A4442233332244442233332244442233332244442233332244442233332244442233332244442233332244442233332244442233332244442233332244442A.
.A4444422224444444422224444444422224444444422224444444422224444444422224444444422224444444422224444444422224444444422224444444A.
..AA444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444AA..
....AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA....
```

#### frame_curse_zoom (128 x 176)

The Curse frame, zoom size.

Legend: `12345` tones 1 to 5 of the card type's row (section 2.1); `A` Ink `2A1A1C`; `B` Paper `F4E8CB`; `C` Paper Shade `D9C9A3`; `D` Paper Light `FFF8E6`; `.` left out (the picture window and the cut corners).

```
......AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA......
.....A11111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111111A.....
.....A22222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222A.....
...AA3333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333AA...
...A555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555A...
..A35DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDB43A..
..A35DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC43A..
.A235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC434A.
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235BCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC4344A
A123444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444344A
A123333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333344A
A123333AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333A................................................................................................................A333344A
A123333AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA333344A
A123333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333344A
A123555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555344A
A1235DDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDDB4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235DBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBC4344A
A1235BCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC4344A
A123444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444344A
A123AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA344A
A123325222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222543344A
A123352522222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222225253344A
A123325353333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333353543344A
A123323533333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333335343344A
A123353353333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333353353344A
A123325333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333543344A
A123353533333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333335353344A
A123325353333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333353543344A
A123323533333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333335343344A
.A2335335333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333335335334A.
..A33253333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333335433A..
..A33545444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444454533A..
...AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA...
...AA3333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333AA...
.....A44444444555555555555555555555555555555555444444444444444455555555555555555555555555555555555555555555555555554444444A.....
.....A44444444444444444444444444444444444444444555555555555555544444444444444444444444444444444444444444444444444444444444A.....
......AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA......
```

### 4.4 Backs and the empty slot

One back design, drawn in a row: **Back** for the supply's own piles and the title deck, **Seat 1 to 4** for each player's deck, hand (computers) and the shuffle. A sun medallion on a lattice of diamonds, corners rounded by 2 px.

#### back_table (56 x 80)

Legend: `12345` tones 1 to 5 of the Back row or a Seat row; `A` Ink.

```
..AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA..
.A2222222222222222222222222222222222222222222222222222A.
A233333333333333333333333333333333333333333333333333334A
A233333333333333333333333333333333333333333333333333334A
A233555555555555555555555555555555555555555555555555334A
A233543343343343343343343343343343343343343343343345334A
A233534433334433334433334433334433334433334433334435334A
A233534433334433334433334433334433334433334433334435334A
A233543343343343343343343343343343343343343343343345334A
A233533334433334433334433334433334433334433334433335334A
A233533334433334433334433334433334433334433334433335334A
A233543343343343343343343343343343343343343343343345334A
A233534433334433334433334433334433334433334433334435334A
A233534433334433334433334433334433334433334433334435334A
A233543343343343343343343343343343343343343343343345334A
A233533334433334433334433334433334433334433334433335334A
A233533334433334433334433334433334433334433334433335334A
A233543343343343343343343343343343343343343343343345334A
A233534433334433334433334433334433334433334433334435334A
A233534433334433334433334433334433334433334433334435334A
A233543343343343343343343343343343343343343343343345334A
A233533334433334433334433334433334433334433334433335334A
A233533334433334433334433334433334433334433334433335334A
A233543343343343343343343343343343343343343343343345334A
A233534433334433334433334433334433334433334433334435334A
A233534433334433334433334433334433334433334433334435334A
A233543343343343343343343343343343343343343343343345334A
A233533334433334433334433334433334433334433334433335334A
A233533334433334433334433334433334433334433334433335334A
A233543343343343343343343343343343343343343343343345334A
A233534433334433334433334AAAAAA433334433334433334435334A
A2335344333344333344333AA441144AA3334433334433334435334A
A23354334334334334334AA4442112444AA43343343343343345334A
A2335333344333344333AA142221122241AA3334433334433335334A
A2335333344333344333A11122211222111A3334433334433335334A
A233543343343343343A4411122AA2211144A343343343343345334A
A233534433334433334A42211AAAAAA11224A433334433334435334A
A23353443333443333A44222AA1111AA22244A33334433334435334A
A23354334334334334A42222A111111A22224A43343343343345334A
A23353333443333443A1111AA111111AA1111A34433334433335334A
A23353333443333443A1111AA111111AA1111A34433334433335334A
A23354334334334334A42222A111111A22224A43343343343345334A
A23353443333443333A44222AA1111AA22244A33334433334435334A
A233534433334433334A42211AAAAAA11224A433334433334435334A
A233543343343343343A4411122AA2211144A343343343343345334A
A2335333344333344333A11122211222111A3334433334433335334A
A2335333344333344333AA142221122241AA3334433334433335334A
A23354334334334334334AA4442112444AA43343343343343345334A
A2335344333344333344333AA441144AA3334433334433334435334A
A233534433334433334433334AAAAAA433334433334433334435334A
A233543343343343343343343343343343343343343343343345334A
A233533334433334433334433334433334433334433334433335334A
A233533334433334433334433334433334433334433334433335334A
A233543343343343343343343343343343343343343343343345334A
A233534433334433334433334433334433334433334433334435334A
A233534433334433334433334433334433334433334433334435334A
A233543343343343343343343343343343343343343343343345334A
A233533334433334433334433334433334433334433334433335334A
A233533334433334433334433334433334433334433334433335334A
A233543343343343343343343343343343343343343343343345334A
A233534433334433334433334433334433334433334433334435334A
A233534433334433334433334433334433334433334433334435334A
A233543343343343343343343343343343343343343343343345334A
A233533334433334433334433334433334433334433334433335334A
A233533334433334433334433334433334433334433334433335334A
A233543343343343343343343343343343343343343343343345334A
A233534433334433334433334433334433334433334433334435334A
A233534433334433334433334433334433334433334433334435334A
A233543343343343343343343343343343343343343343343345334A
A233533334433334433334433334433334433334433334433335334A
A233533334433334433334433334433334433334433334433335334A
A233543343343343343343343343343343343343343343343345334A
A233534433334433334433334433334433334433334433334435334A
A233534433334433334433334433334433334433334433334435334A
A233543343343343343343343343343343343343343343343345334A
A233555555555555555555555555555555555555555555555555334A
A233333333333333333333333333333333333333333333333333334A
A233333333333333333333333333333333333333333333333333334A
.A4444444444444444444444444444444444444444444444444444A.
..AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA..
```

#### back_zoom (128 x 176)

The back at zoom size (a flipped card in a dialog, the title deal).

Legend: `12345` tones 1 to 5 of the Back row or a Seat row; `A` Ink.

```
..AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA..
.A2222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222A.
A222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222222A
A223333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333344A
A223333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333344A
A223333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333344A
A223333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333344A
A223333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333344A
A223333355555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555553333344A
A223333354333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343353333344A
A223333353433334333343333433334333343333433334333343333433334333343333433334333343333433334333343333433334333343333433353333344A
A223333353343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333353333344A
A223333353334433333333443333333344333333334433333333443333333344333333334433333333443333333344333333334433333333443333353333344A
A223333353334433333333443333333344333333334433333333443333333344333333334433333333443333333344333333334433333333443333353333344A
A223333353343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333353333344A
A223333353433334333343333433334333343333433334333343333433334333343333433334333343333433334333343333433334333343333433353333344A
A223333354333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343353333344A
A223333353333333344333333334433333333443333333344333333334433333333443333333344333333334433333333443333333344333333334453333344A
A223333353333333344333333334433333333443333333344333333334433333333443333333344333333334433333333443333333344333333334453333344A
A223333354333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343353333344A
A223333353433334333343333433334333343333433334333343333433334333343333433334333343333433334333343333433334333343333433353333344A
A223333353343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333353333344A
A223333353334433333333443333333344333333334433333333443333333344333333334433333333443333333344333333334433333333443333353333344A
A223333353334433333333443333333344333333334433333333443333333344333333334433333333443333333344333333334433333333443333353333344A
A223333353343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333353333344A
A223333353433334333343333433334333343333433334333343333433334333343333433334333343333433334333343333433334333343333433353333344A
A223333354333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343353333344A
A223333353333333344333333334433333333443333333344333333334433333333443333333344333333334433333333443333333344333333334453333344A
A223333353333333344333333334433333333443333333344333333334433333333443333333344333333334433333333443333333344333333334453333344A
A223333354333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343353333344A
A223333353433334333343333433334333343333433334333343333433334333343333433334333343333433334333343333433334333343333433353333344A
A223333353343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333353333344A
A223333353334433333333443333333344333333334433333333443333333344333333334433333333443333333344333333334433333333443333353333344A
A223333353334433333333443333333344333333334433333333443333333344333333334433333333443333333344333333334433333333443333353333344A
A223333353343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333353333344A
A223333353433334333343333433334333343333433334333343333433334333343333433334333343333433334333343333433334333343333433353333344A
A223333354333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343353333344A
A223333353333333344333333334433333333443333333344333333334433333333443333333344333333334433333333443333333344333333334453333344A
A223333353333333344333333334433333333443333333344333333334433333333443333333344333333334433333333443333333344333333334453333344A
A223333354333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343353333344A
A223333353433334333343333433334333343333433334333343333433334333343333433334333343333433334333343333433334333343333433353333344A
A223333353343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333353333344A
A223333353334433333333443333333344333333334433333333443333333344333333334433333333443333333344333333334433333333443333353333344A
A223333353334433333333443333333344333333334433333333443333333344333333334433333333443333333344333333334433333333443333353333344A
A223333353343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333353333344A
A223333353433334333343333433334333343333433334333343333433334333343333433334333343333433334333343333433334333343333433353333344A
A223333354333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343353333344A
A223333353333333344333333334433333333443333333344333333334433333333443333333344333333334433333333443333333344333333334453333344A
A223333353333333344333333334433333333443333333344333333334433333333443333333344333333334433333333443333333344333333334453333344A
A223333354333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343353333344A
A223333353433334333343333433334333343333433334333343333433334333343333433334333343333433334333343333433334333343333433353333344A
A223333353343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333353333344A
A223333353334433333333443333333344333333334433333333443333333344333333334433333333443333333344333333334433333333443333353333344A
A223333353334433333333443333333344333333334433333333443333333344333333334433333333443333333344333333334433333333443333353333344A
A223333353343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333353333344A
A223333353433334333343333433334333343333433334333343333433334333343333433334333343333433334333343333433334333343333433353333344A
A223333354333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343353333344A
A223333353333333344333333334433333333443333333344333333334433333333443333333344333333334433333333443333333344333333334453333344A
A223333353333333344333333334433333333443333333344333333334433333333443333333344333333334433333333443333333344333333334453333344A
A223333354333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343353333344A
A223333353433334333343333433334333343333433334333343333433334333343333433334333343333433334333343333433334333343333433353333344A
A223333353343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333353333344A
A223333353334433333333443333333344333333334433333333443333333344333333334433333333443333333344333333334433333333443333353333344A
A223333353334433333333443333333344333333334433333333443333333344333333334433333333443333333344333333334433333333443333353333344A
A223333353343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333353333344A
A2233333534333343333433334333343333433334333343333433334333AAAAAAAAAA3433334333343333433334333343333433334333343333433353333344A
A2233333543333334334333333433433333343343333334334333333AAA4111111114AAA3333433433333343343333334334333333433433333343353333344A
A22333335333333334433333333443333333344333333334433333AA4444111111114444AA33344333333334433333333443333333344333333334453333344A
A223333353333333344333333334433333333443333333344333AA44422221111112222444AA344333333334433333333443333333344333333334453333344A
A2233333543333334334333333433433333343343333334334AA442222222111111222222244AA3433333343343333334334333333433433333343353333344A
A223333353433334333343333433334333343333433334333AA14222222221111112222222241AA343333433334333343333433334333343333433353333344A
A22333335334334333333433433333343343333334334333A111222222222111111222222222111A34334333333433433333343343333334334333353333344A
A2233333533344333333334433333333443333333344333A11111222222221111112222222211111A3443333333344333333334433333333443333353333344A
A223333353334433333333443333333344333333334433A1111111222222211111122222221111111A443333333344333333334433333333443333353333344A
A22333335334334333333433433333343343333334334AA1111111122222221111222222211111111AA34333333433433333343343333334334333353333344A
A22333335343333433334333343333433334333343333A111111111222222211112222222111111111A33433334333343333433334333343333433353333344A
A2233333543333334334333333433433333343343333A44211111111222222111122222211111111244A3343343333334334333333433433333343353333344A
A2233333533333333443333333344333333334433333A42221111111122222111122222111111112224A3334433333333443333333344333333334453333344A
A223333353333333344333333334433333333443333A4222221111111222AAAAAAAA2221111111222224A334433333333443333333344333333334453333344A
A223333354333333433433333343343333334334333A42222222111111AA11111111AA11111122222224A343343333334334333333433433333343353333344A
A22333335343333433334333343333433334333343A44222222221111AA1111111111AA11112222222244A33334333343333433334333343333433353333344A
A22333335334334333333433433333343343333334A4222222222221A11111111111111A1222222222224A33333433433333343343333334334333353333344A
A22333335333443333333344333333334433333333A422222222222AA11111111111111AA222222222224A33333344333333334433333333443333353333344A
A2233333533344333333334433333333443333333A4422222222222A1111111111111111A2222222222244A3333344333333334433333333443333353333344A
A2233333533433433333343343333334334333333A112222222222A111111111111111111A222222222211A3333433433333343343333334334333353333344A
A2233333534333343333433334333343333433334A111111112222A111111111111111111A222211111111A3334333343333433334333343333433353333344A
A2233333543333334334333333433433333343343A111111111111A111111111111111111A111111111111A3343333334334333333433433333343353333344A
A2233333533333333443333333344333333334433A111111111111A111111111111111111A111111111111A4433333333443333333344333333334453333344A
A2233333533333333443333333344333333334433A111111111111A111111111111111111A111111111111A4433333333443333333344333333334453333344A
A2233333543333334334333333433433333343343A111111111111A111111111111111111A111111111111A3343333334334333333433433333343353333344A
A2233333534333343333433334333343333433334A111111112222A111111111111111111A222211111111A3334333343333433334333343333433353333344A
A2233333533433433333343343333334334333333A112222222222A111111111111111111A222222222211A3333433433333343343333334334333353333344A
A2233333533344333333334433333333443333333A4422222222222A1111111111111111A2222222222244A3333344333333334433333333443333353333344A
A22333335333443333333344333333334433333333A422222222222AA11111111111111AA222222222224A33333344333333334433333333443333353333344A
A22333335334334333333433433333343343333334A4222222222221A11111111111111A1222222222224A33333433433333343343333334334333353333344A
A22333335343333433334333343333433334333343A44222222221111AA1111111111AA11112222222244A33334333343333433334333343333433353333344A
A223333354333333433433333343343333334334333A42222222111111AA11111111AA11111122222224A343343333334334333333433433333343353333344A
A223333353333333344333333334433333333443333A4222221111111222AAAAAAAA2221111111222224A334433333333443333333344333333334453333344A
A2233333533333333443333333344333333334433333A42221111111122222111122222111111112224A3334433333333443333333344333333334453333344A
A2233333543333334334333333433433333343343333A44211111111222222111122222211111111244A3343343333334334333333433433333343353333344A
A22333335343333433334333343333433334333343333A111111111222222211112222222111111111A33433334333343333433334333343333433353333344A
A22333335334334333333433433333343343333334334AA1111111122222221111222222211111111AA34333333433433333343343333334334333353333344A
A223333353334433333333443333333344333333334433A1111111222222211111122222221111111A443333333344333333334433333333443333353333344A
A2233333533344333333334433333333443333333344333A11111222222221111112222222211111A3443333333344333333334433333333443333353333344A
A22333335334334333333433433333343343333334334333A111222222222111111222222222111A34334333333433433333343343333334334333353333344A
A223333353433334333343333433334333343333433334333AA14222222221111112222222241AA343333433334333343333433334333343333433353333344A
A2233333543333334334333333433433333343343333334334AA442222222111111222222244AA3433333343343333334334333333433433333343353333344A
A223333353333333344333333334433333333443333333344333AA44422221111112222444AA344333333334433333333443333333344333333334453333344A
A22333335333333334433333333443333333344333333334433333AA4444111111114444AA33344333333334433333333443333333344333333334453333344A
A2233333543333334334333333433433333343343333334334333333AAA4111111114AAA3333433433333343343333334334333333433433333343353333344A
A2233333534333343333433334333343333433334333343333433334333AAAAAAAAAA3433334333343333433334333343333433334333343333433353333344A
A223333353343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333353333344A
A223333353334433333333443333333344333333334433333333443333333344333333334433333333443333333344333333334433333333443333353333344A
A223333353334433333333443333333344333333334433333333443333333344333333334433333333443333333344333333334433333333443333353333344A
A223333353343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333353333344A
A223333353433334333343333433334333343333433334333343333433334333343333433334333343333433334333343333433334333343333433353333344A
A223333354333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343353333344A
A223333353333333344333333334433333333443333333344333333334433333333443333333344333333334433333333443333333344333333334453333344A
A223333353333333344333333334433333333443333333344333333334433333333443333333344333333334433333333443333333344333333334453333344A
A223333354333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343353333344A
A223333353433334333343333433334333343333433334333343333433334333343333433334333343333433334333343333433334333343333433353333344A
A223333353343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333353333344A
A223333353334433333333443333333344333333334433333333443333333344333333334433333333443333333344333333334433333333443333353333344A
A223333353334433333333443333333344333333334433333333443333333344333333334433333333443333333344333333334433333333443333353333344A
A223333353343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333353333344A
A223333353433334333343333433334333343333433334333343333433334333343333433334333343333433334333343333433334333343333433353333344A
A223333354333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343353333344A
A223333353333333344333333334433333333443333333344333333334433333333443333333344333333334433333333443333333344333333334453333344A
A223333353333333344333333334433333333443333333344333333334433333333443333333344333333334433333333443333333344333333334453333344A
A223333354333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343353333344A
A223333353433334333343333433334333343333433334333343333433334333343333433334333343333433334333343333433334333343333433353333344A
A223333353343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333353333344A
A223333353334433333333443333333344333333334433333333443333333344333333334433333333443333333344333333334433333333443333353333344A
A223333353334433333333443333333344333333334433333333443333333344333333334433333333443333333344333333334433333333443333353333344A
A223333353343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333353333344A
A223333353433334333343333433334333343333433334333343333433334333343333433334333343333433334333343333433334333343333433353333344A
A223333354333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343353333344A
A223333353333333344333333334433333333443333333344333333334433333333443333333344333333334433333333443333333344333333334453333344A
A223333353333333344333333334433333333443333333344333333334433333333443333333344333333334433333333443333333344333333334453333344A
A223333354333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343353333344A
A223333353433334333343333433334333343333433334333343333433334333343333433334333343333433334333343333433334333343333433353333344A
A223333353343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333353333344A
A223333353334433333333443333333344333333334433333333443333333344333333334433333333443333333344333333334433333333443333353333344A
A223333353334433333333443333333344333333334433333333443333333344333333334433333333443333333344333333334433333333443333353333344A
A223333353343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333353333344A
A223333353433334333343333433334333343333433334333343333433334333343333433334333343333433334333343333433334333343333433353333344A
A223333354333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343353333344A
A223333353333333344333333334433333333443333333344333333334433333333443333333344333333334433333333443333333344333333334453333344A
A223333353333333344333333334433333333443333333344333333334433333333443333333344333333334433333333443333333344333333334453333344A
A223333354333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343353333344A
A223333353433334333343333433334333343333433334333343333433334333343333433334333343333433334333343333433334333343333433353333344A
A223333353343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333353333344A
A223333353334433333333443333333344333333334433333333443333333344333333334433333333443333333344333333334433333333443333353333344A
A223333353334433333333443333333344333333334433333333443333333344333333334433333333443333333344333333334433333333443333353333344A
A223333353343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333353333344A
A223333353433334333343333433334333343333433334333343333433334333343333433334333343333433334333343333433334333343333433353333344A
A223333354333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343353333344A
A223333353333333344333333334433333333443333333344333333334433333333443333333344333333334433333333443333333344333333334453333344A
A223333353333333344333333334433333333443333333344333333334433333333443333333344333333334433333333443333333344333333334453333344A
A223333354333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343353333344A
A223333353433334333343333433334333343333433334333343333433334333343333433334333343333433334333343333433334333343333433353333344A
A223333353343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333353333344A
A223333353334433333333443333333344333333334433333333443333333344333333334433333333443333333344333333334433333333443333353333344A
A223333353334433333333443333333344333333334433333333443333333344333333334433333333443333333344333333334433333333443333353333344A
A223333353343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333353333344A
A223333353433334333343333433334333343333433334333343333433334333343333433334333343333433334333343333433334333343333433353333344A
A223333354333333433433333343343333334334333333433433333343343333334334333333433433333343343333334334333333433433333343353333344A
A223333355555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555555553333344A
A223333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333344A
A223333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333344A
A223333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333344A
A223333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333344A
A223333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333333344A
A224444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444A
.A2444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444444A.
..AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA..
```

#### empty_slot (56 x 80)

An empty pile: a dashed outline (2 on, 2 off) in **Slot** `6B4D45`. On it, in Slot: the card's title (3 x 5, centred, row 34) and EMPTY (3 x 5, at (19, 42)). Its badge shows 0 in Text Dim.

Legend: `A` Slot `6B4D45`.

```
....AA..AA..AA..AA..AA..AA..AA..AA..AA..AA..AA..AA..AA..
.A....................................................A.
........................................................
........................................................
A......................................................A
A......................................................A
........................................................
........................................................
A......................................................A
A......................................................A
........................................................
........................................................
A......................................................A
A......................................................A
........................................................
........................................................
A......................................................A
A......................................................A
........................................................
........................................................
A......................................................A
A......................................................A
........................................................
........................................................
A......................................................A
A......................................................A
........................................................
........................................................
A......................................................A
A......................................................A
........................................................
........................................................
A......................................................A
A......................................................A
........................................................
........................................................
A......................................................A
A......................................................A
........................................................
........................................................
A......................................................A
A......................................................A
........................................................
........................................................
A......................................................A
A......................................................A
........................................................
........................................................
A......................................................A
A......................................................A
........................................................
........................................................
A......................................................A
A......................................................A
........................................................
........................................................
A......................................................A
A......................................................A
........................................................
........................................................
A......................................................A
A......................................................A
........................................................
........................................................
A......................................................A
A......................................................A
........................................................
........................................................
A......................................................A
A......................................................A
........................................................
........................................................
A......................................................A
A......................................................A
........................................................
........................................................
A......................................................A
A......................................................A
.A....................................................A.
....AA..AA..AA..AA..AA..AA..AA..AA..AA..AA..AA..AA..AA..
```

### 4.5 The glance line (the price strip of a table card)

My addition, so a table card can be read without the zoom and still carries no rules text: the card's fixed bonuses as tokens (a number in 3 x 5 Ink and a 5 x 5 token) or one short word. One token is drawn bigger (5 x 7 number and an 8 x 8 coin or shield), centred in x 20 to 51, row 49. Two fit in one row (row 50) when they fit in 32 px, otherwise two rows (rows 47 and 54). The data belongs in `CardInfo` beside the cost:

| Card | Glance |
|---|---|
| COPPER | +1 [coin] |
| SILVER | +2 [coin] |
| GOLD | +3 [coin] |
| ESTATE | 1 [vp] |
| DUCHY | 3 [vp] |
| PROVINCE | 6 [vp] |
| CURSE | -1 [vp] |
| CELLAR | +1 [action]  SWAP |
| MOAT | +2 [card]  SAFE |
| VILLAGE | +1 [card]  +2 [action] |
| WOODCUTTER | +1 [buy]  +2 [coin] |
| WORKSHOP | GAIN  4 [coin] |
| SMITHY | +3 [card] |
| MILITIA | +2 [coin]  HIT |
| REMODEL | TRASH  +2 |
| MARKET | +1 [card]  +1 [action]  +1 [buy]  +1 [coin] |
| COUNCIL ROOM | +4 [card]  +1 [buy] |

### 4.6 States of a card (all drawn, none faked)

| State | Where | Treatment (and the mark that is not colour) |
|---|---|---|
| normal | hand, play, supply | as drawn, shadow 1 px |
| hover | any | raised 2 px, a 1 px Hover ring (`F2E6C8`) just outside the keyline; the zoom card shows after 250 ms |
| playable | hand | raised 4 px, a 1 px Glow ring and a dotted Glow Dim ring at 2 px; **mark: raised** |
| not playable | hand | not raised, no ring, the picture window covered by a 50 percent checker of Desk Dark; **mark: the dimmed picture** |
| selected | hand in a choice | raised 8 px, a 1 px Select ring and a 2 px Glow ring, the `tick` at (44, 3); **mark: the tick** |
| cannot | any click refused | the shake (section 9), a 1 px Danger ring and the `nope` mark at (44, 3) for 300 ms; the hint line says why for 2 s |
| cannot choose | hand or supply during a choice | the whole card under a 50 percent checker of Desk Dark |
| affordable | supply, buy phase or a gain | the Glow ring and the dotted ring; **mark: the ring** |
| too expensive | supply, buy phase | the picture dimmed and the `lock` padlock on the cost coin at (8, 48); **mark: the padlock** |
| empty | supply | the empty slot (4.4) |

**Piles**: 1 card, no stack; 2 to 5, one card edge 2 px right and down (Ink keyline, Back 4 fill); 6 or more, a second edge at 4 px (Back 5). The **count badge** (11 x 13 for one digit, 17 x 13 for two) has its top right corner at the card's (58, -4): Ink, a 1 px Badge Rim, a Badge plate, digits 5 x 7 at (3, 3) in Text, **Text Warn when 2 or fewer** (a pile about to run out), Text Dim at 0. The **cost** is the coin in the price strip.

## 5. The card pictures

All 31 cards in both sizes, on the picture palette (2.3). Each picture is one object or one small scene, lit from the top left, with an Ink keyline round the things and none round the sky and the far hills. The table picture is its own drawing: fewer parts, thicker shapes, no hatching.

| Card | The picture |
|---|---|
| Copper | one copper coin stamped with a tower, on a dark cloth |
| Silver | two silver coins stamped with a crescent moon, night blue, two stars |
| Gold | a stack of gold coins and one leaning coin stamped with a crown, on red |
| Estate | a cottage with a straw roof and a chimney on a green hill, a fence, a tree, smoke |
| Duchy | a manor: a hall between two towers with red roofs, a gate, a pennant |
| Province | a castle on a hill: curtain wall, two towers with banners, the keep, its gate |
| Curse | a scowling rain cloud with a lightning bolt raining on a sad sprout in a pot |
| Cellar | a dark cellar: stone steps up to a pale arch, three barrels, a candle, a mouse |
| Moat | a duck in a little helmet on guard in the moat in front of a tower |
| Village | three houses and a well, red and straw roofs |
| Woodcutter | an axe in a stump, logs, pines behind |
| Workshop | a bench with a half made chair, a mallet, tools on the wall, a window |
| Smithy | the forge with its fire, the anvil with a red hot bar, the hammer up, sparks |
| Militia | two crossed pitchforks behind a red round shield with a white stripe |
| Remodel | a half built stone wall, a ladder, a crane lifting a new block |
| Market | a stall with a striped awning: fruit, a fish, a coin sign |
| Council Room | a hall with tall windows and a red banner, a round table with candles and papers |
| Gardens | a walled garden: hedges in rows, a gate, a little fountain |
| Feast | a roast on a platter with a candle, a cup and grapes |
| Throne Room | an empty throne on a dais, two red curtains |
| Witch | a cauldron bubbling green with a pointed hat hung on its handle |
| Library | shelves of books and a ladder, one book open on a stand |
| Bureaucrat | a desk piled with papers and a big red seal stamp |
| Thief | a masked face peeking over a sack of coins |
| Spy | a spyglass looking out of a round window at night |
| Mine | a mine mouth with a cart of ore on rails and a lantern |
| Moneylender | a scale with coins on one pan and a ledger |
| Festival | bunting, a drum and a maypole ribbon |
| Laboratory | flasks and a glass coil on a bench, one flask glowing |
| Chapel | a small stone chapel with one bell, a candle in the door |
| Adventurer | a pack, a rope and a map with a red cross |

#### pic_copper_zoom (112 x 72)

Legend: the picture palette (2.3).

```
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAAAAAAAAAAAAAAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAAAAQQQQQQQQQQQQQQAAAAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAAQQQQRRRRRRRRRRRRRRQQQQAAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAAQQRRRRRRRRRRRRRRRRRRRRRRQQAAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAAQQRRRRRRRRRRRRRRRRRRRRRRRRRRQQAAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAQQRRRRRRRRRJRRJRRJRRJRRJRRRRRRRRQQAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAAQRRRRRRRJRRJQQJQQJQQJQQJQRJRRRRRRRRQAAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAQQRRRRRRRJQQJQQJQQQQQQQQJQQJQQJRRRRRRRQQAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAQRRRRRRRRJQQJQQQQQQQQQQQQQQQQQJQQJRRRRRRRQAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAQRRRRRBRQJQQQQQQQQQQQQQQQQQQQQQQQJQQJRRRRRRQAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAQRRRRRJQQJQQQQQQQQQQQQQQQQQQQQQQQQQQJQQJRRRRRQAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAQRRRRRJQQJQQQQQQQQQQQQQQQQQQQQQQQQQQQQQJQRRRRRRQAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAQRRRRBQQJQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQJRRRRRJAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAQRRRRJQQJQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQJRRRRQAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXAQRRRRJQQJQQQQQQQQQRRQQRRQQRRQQRRQQQQQQQQQQQQJQRRRRRQAXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXAQRRRJQQJQQQQQQQQQQRJQQRJQQRJQQRJQQQQQQQQQQQQQQJRRRRJAXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXAQRRRRRQJQQQQQQQQQQQRRRRRRRRRRRRRRRRQQQQQQQQQQQQQRRRRRQAXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXAQRRRRQJQQQQQQQQQQQQRJJRRRRRRRRRRJJJQQQQQQQQQQQQQJRRRRJAXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXAQRRRRRJQQQQQQQQQQQQQQQQRRRRRRRRRJQQQQQQQQQQQQQQQQQRRRRRQAXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXAQRRRRJQQQQQQQQQQQQQQQQQRRRRRRRRRJQQQQQQQQQQQQQQQQQJRRRRJAXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXAQRRRJQQQQQQQQQQQQQQQQQQRRRRRRRRRJQQQQQQQQQQQQQQQQQQRRRRJAXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXAQRRRRQJQQQQQQQQQQQQQQQQRRRRRRRRRJQQQQQQQQQQQQQQQQQQJRRRJAXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXAQRRRRQJQQQQQQQQQQQQQQQQQRRRRRRRRRJQQQQQQQQQQQQQQQQQQQRRRRQAXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXAQRRRRJQQQQQQQQQQQQQQQQQQRRRRRRRRRJQQQQQQQQQQQQQQQQQQQJRRRJAXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXAQRRRJQQQQQQQQQQQQQQQQQQQRRRRRRRRRJQQQQQQQQQQQQQQQQQQJRRRRJAXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXAQRRRRQJQQQQQQQQQQQQQQQQQRRRRRRRRRJQQQQQQQQQQQQQQQQQQQRRRRJAXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXAQRRRRJQQQQQQQQQQQQQQQQQQRRRRRRRRRJQQQQQQQQQQQQQQQQQQQJRRRJAXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXAQRRRJQQQQQQQQQQQQQQQQQQQRRRRRRRRRJQQQQQQQQQQQQQQQQQQJRRRRJAXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXAQRRRRQJQQQQQQQQQQQQQQQQQRRRRRRRRRJQQQQQQQQQQQQQQQQQQQRRRRJAXXXXXXXXXXXXXXXXXXXXIIIIII
XXXXXXXXXXXXXXXXXXXXXXXXXXAQRRRRJQQQQQQQQQQQQQQQQQQRRRRJJJRRJQQQQQQQQQQQQQQQQQQQJRRRJAXXXXXXXIIIIIIIIIIIIIJJJJJX
XXXXXXXXXXXXXXXXXXXXXXXXXXAQRRRJQQQQQQQQQQQQQQQQQQQRRRRJJJRRJQQQQQQQQQQQQQQQQQQJRRRRJAXIIIIIIJJJJJJJJJJJJJJJJJJX
XXXXXXXXXXXXXXXXXXXXXXXXXXXAQRRRRJQQQQQQQQQQQQQQQQQRRRRJJJRRJQQQQQQQQQQQQQQQQQQRRRRJAXXJJJJJJJJJJJJJJJJJJJJJJJJX
XXXXXXXXXXXXXXXXXXXXXXXXXXXAQRRRJQQQQQQQQQQQQQQQQQQRRRRJJJRRJQQQQQQQQQQQQQQQQQQRRRRJAXXJJJJJJJJJJJJJJJJJJJJJJJJX
XXXXXXXXXXXXXXXXXXXXXXXXXXXAQRRRRQJQQQQQQQQQQQQQQQQRRRRJJJRRJQQQQQQQQQQQQQQQQQQJRRRJAXXJJJJJJJJJJJJJJJJJJJJJJJJX
XXXXXXXXXXXXXXXXXXXXXXXXXXXAQRRRRJQQQQQQQQQQQQQQQQQRJJJJJJJJJQQQQQQQQQQQQQQQQQJRRRRJAXJJJJJJJJJJJJJJJJJJJJJJJJJX
XXXXXXXXXXXXXXXIIIIIIIIIIIIIAQRRRRQJQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQJRRRRJAXXJJJJJJJJJJJJJJJJJJJJJJJJJX
XXIIIIIIIIIIIIIJJJJJJJJJJJJJAQRRRRJQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQJRRRRRJAXXJJJJJJJJJJJJJJJJJJJJJJJJJX
IIJJJJJJJJJJJJJJJJJJJJJJJJJJJAQRRRRQJQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQRRRRJAXXXJJJJJJJJJJJJJJJJJJJJJJJJJX
IJJJJJJJJJJJJJJJJJJJJJJJJJJJJAQRRRRJQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQRRRRRJAXXJJJJJJJJJJJJJJJJJJJJJJJJJJX
IJJJJJJJJJJJJJJJJJJJJJJJJJJJJJAQRRRRRJQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQRRRRRJAXXXJJJJJJJJJJJJJJJJJJJJJJJJJJX
IJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJAQRRRRRQJQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQRRRRRJAXXXJJJJJJJJJJJJJJJJJJJJJJJJJJJX
IJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJAQRRRRRJQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQRRRRRRJAXXXJJJJJJJJJJJJJJJJJJJJJJJJJJJX
IJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJAQRRRRRRJQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQRRRRRRJAXXXJJJJJJJJJJJJJJJJJJJJJJJJJJJJX
IJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJAQRRRRRRRJQQQQQQQQQQQQQQQQQQQQQQQQQQJRRRRRRRJAXXXJJJJJJJJJJJJJJJJJJJJJJJJJJJJJX
IJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJAQRRRRRRRQJQQQQQQQQQQQQQQQQQQQQQQQJRRRRRRRJAXXXXJJJJJJJJJJJJJJJJJJJJJJJJJJJJJX
IJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJAQRRRRRRJRRJQQQQQQQQQQQQQQQQQQQRJRRRRRRRJAXXXXJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJX
IJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJAQJRRRRRRRRRJQQJQQQQQQQQQQQJRRRRRRRRRJJAXXXXJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJX
IJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJAAQJRRRRRRRRRJRRJRRJRRJRRJRRRRRRRRJJAAXXXXJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJX
IJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJXAAQRRRRRRRRRRRRRRRRRRRRRRRRRRRRJAAXXXXXJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJX
IJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJXXAQJJRRRRRRRRRRRRRRRRRRRRRRJJJAXXXXXXJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJX
IJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJXAAAQJJRRRRRRRRRRRRRRRRJJJAAAXXXXXJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJX
IJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJXXAAAQJJJJJJJJJJJJJJJAAAXXXXXXJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJX
IJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJXXXXAAAAAAAAAAAAAAAAXXXXXXXXJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJX
IJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJXXXXXXXXXXXXXXXXXXXXXXJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJX
IJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJXXXXXXXXXXXXXXXXJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJX
IJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJX
IJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJX
IJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJX
IJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJX
IJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJX
IJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJX
IJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJX
IJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJX
IXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
```

#### pic_copper_table (48 x 28)

Legend: the picture palette (2.3).

```
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXAAAAXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXAAAQQQQAAAXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXAAQQQRRRRQQQAAXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXAQQRRRRRRRRRRQQAXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXAQRRRRRQQQQRRRRRQAXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXAQRBRQQQQQQQQQQRRRQAXXXXXXXXXXXXXX
XXXXXXXXXXXXXAQRRRQQQJJJJJJJQQRRRQAXXXXXXXXXXXXX
XXXXXXXXXXXXXAQRRQQQQJJJJJJJQQQRRJAXXXXXXXXXXXXX
XXXXXXXXXXXXAQRRQQQQQQQJJJQQQQQQRRQAXXXXXXXXXXXX
XXXXXXXXXXXXAQRRQQQQQQQJJJQQQQQQRRJAXXXXXXXXXXXX
XXXXXXXXXXXXAQRRQQQQQQQJJJQQQQQQRRJAXXXXXXXXXXXX
XXXXXXXXXXXXAQRRQQQQQQQJJJQQQQQQRRJAXXXXXXXXXXXX
XXXXXXXXXXXXAQRRQQQQQQQJJJQQQQQQRRJAXXXXXIIIIIII
XXXXXXXXXXXXAQRRQQQQQQQJJJQQQQQQRRJAIIIIIJJJJJJX
XXXXXXXXXXXXAQRRQQQQQQQJJJQQQQQQRRJAJJJJJJJJJJJX
IIIIIIIIIIIIJAQRRQQQQQQQQQQQQQQRRJAXJJJJJJJJJJJX
IJJJJJJJJJJJJAQRRRQQQQQQQQQQQQRRRJAXJJJJJJJJJJJX
IJJJJJJJJJJJJJAQRRRQQQQQQQQQQRRRJAXJJJJJJJJJJJJX
IJJJJJJJJJJJJJJAQRRRRRRQQRRRRRRJAXXJJJJJJJJJJJJX
IJJJJJJJJJJJJJJJAQJRRRRRRRRRRJJAXXJJJJJJJJJJJJJX
IJJJJJJJJJJJJJJJJAAQJJJRRJJJJAAXXJJJJJJJJJJJJJJX
IJJJJJJJJJJJJJJJJJXAAAAQJAAAAXXXJJJJJJJJJJJJJJJX
IJJJJJJJJJJJJJJJJJJJXXXAAXXXXXJJJJJJJJJJJJJJJJJX
IJJJJJJJJJJJJJJJJJJJJJJJXXJJJJJJJJJJJJJJJJJJJJJX
IJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJX
IXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
```

#### pic_silver_zoom (112 x 72)

Legend: the picture palette (2.3).

```
WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW
WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW
WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW
WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW
WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW
WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW
WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW
WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW
WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWAAAAAWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW
WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWAAAAABBBBBAAAAAWWWWWWWWWWWVWWWWWWWWWWWWWWWWWWWWW
WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWAABBBBBKKKKKBBBBBAAAWWWWWWWVUVWWWWWWWWWWWWWWWWWWWW
WWWWWWWWWWWWWWVWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWAABBKKKKKKKKKKKKKKKBBBAWWWWWWWVWWWWWWWWWWWWWWWWWWWWW
WWWWWWWWWWWWWVUVWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWAABBKKKKKKKKKKKKKKKKKKKKBAAWWWWWWWWWWWWWWWWWWWWWWWWWWW
WWWWWWWWWWWWWWVWWWWWWWWWWWWWWWWWWWAAAAAAAAAAAAAWWWWWWWWWWABBKKKKKKKKKKKKKLKKKKKKKKKBBAWWWWWWWWWWWWWWWWWWWWWWWWWW
WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWAAABBBBBBBBBBBBBAAWWWWWWWABKKKKKKKKKKKKKKKKKKKLKKKKKKKBAAWWWWWWWWWWWWWWWWWWWWWWWW
WWWWWWWWWWWWWWWWWWWWWWWWWWWWWAABBBKKKKKKKKKKKKKBBAAAWWWABKKKKKKKKKKKKKKKKKKKKKKKLKKKKKBBAWWWWWWWWWWWWWWWWWWWWWWW
WWWWWWWWWWWWWWWWWWWWWWWWWWWAABBKKKKKKKKKKKKKKKKKKBBBAWABKKKKKKKBKKKKKKKKKKKKKKKKKLKKKKKKBAWWWWWWWWWWWWWWWWWWWWWW
WWWWWWWWWWWWWWWWWWWWWWWWWWABBKKKKKKKKKKKKKKKKKKKKKKKBABKKKKKKKKBKKKKKKKKKKKKKKKKKKKLKKKKKBAWWWWWWWWWWWWWWWWWWWWW
WWWWWWWWWWWWWWWWWWWWWWWWWABKKKKKKKKKKKKKKKKKKLKKKKKKABKKKKKKKKBKKKKKKKKKKKKKKKKKKKKKLKKKKLAWWWWWWWWWWWWWWWWWWWWW
WWWWWWWWWWWWWWWWWWWWWWWWABKKKKKKKKKKKKKKKKKKKKKKLKKABKKKKKKKKBKKKKKKKKKKKKKKKKKKKKKKKLKKKKBAWWWWWWWWWWWWWWWWWWWW
WWWWWWWWWWWWWWWWWWWWWWWABKKKKKKKKKKKKKKKKKKKKKKKKLKABKKKKKKKBKKKKKKKKKKKKKKKKKKKKKKKKKLKKKKBAWWWWWWWWWWWWWWWWWWW
WWWWWWWWWWWWWWWWWWWWWWABKKKKKKKKBKKKKKKKKKKKKKKKKKABKKKKKKKKBKKKKKKKKKKKKKKKKKKKKKKKKKKLKKKLAWWWWWWWWWWWWWWWWWWW
WWWWWWWWWWWWWWWWWWWWWABKKKKKKKKBKKKKKKKKKKKKKKKKKABKKKKKKKKBKKKKKKKKKKKKKKKKKKKKKKKKKKKLKKKKBAWWWWWWWWWWWWWWWWWW
WWWWWWWWWWWWWWWWWWWWABKKKKKKKKBKKKKKKKKKKKKKKKKKKABKKKKKKKBKKKKKKKKKKKKKKKKKKKKKKKKKKKKKLKKKLAWWWWWWWWWWWWWWWWWW
WWWWWWWWWWWWWWWWWWWABKKKKKKKKKBKKKKKKKKKKKKKKKKKKABKKKKKKBKKKKKKKKKKMMMKKKKKKKKKKKKKKKKKLKKKKBAWWWWWWWWWWWWWWWWW
WWWWWWWWWWWWWWWWWWWABKKKKKKKKBKKKKKKKKKKKKKKKKKKABKKKKKKKBKKKKKKKKMMMMKKKKKKKKKKKKKKKKKKKLKKKLAWWWWWWWWWWWWWWWWW
WWWWWWWWWWWWWWWWWWABKKKKKKKKBKKKKKKKKKKKKKKKKKKKABKKKKKKBKKKKKKKKMMMMKKKKKKKKKKKKKKKKKKKKLKKKLAXWWWWWWWWWWWWWWWW
WWWWWWWWWWWWWWWWWWABKKKKKKKBKKKKKKKKKKKKKKKKKKKKABKKKKKBKKKKKKKKMMMMMKKKKKKKKKKKKKKKKKKKKKLKKKBAWWWWWWWWWWWWWWWW
WWWWWWWWWWWWWWWWWABKKKKKKKKBKKKKKKKKKKMMKKKKKKKABKKKKKKKKKKKKKKMMMMMKKKKKKKKKKKKKKKKKKKKKKLKKKLAWWWWWWWWWWWWWWWW
WWWWWWWWWWWWWWWWWABKKKKKKKBKKKKKKKKMMMMKKKKKKKKABKKKKKKKKKKKKKMMMMMMKKKKKKKKKKKKKKKKKKKKKKLKKKLAXWWWWWWWWWWWWWWW
WWWWWWWWWWWWWWWWWABKKKKKKBKKKKKKKKMMMMKKKKKKKKKABKKKKKKKKKKKKKMMMMMMKKKKKKKKKKKKKKKKKKKKKKLKKKLAXWWWWWWWWWWWWWWW
WWWWWWWWWWWWWWWWABKKKKKKBKKKKKKKKMMMMKKKKKKKKKKABKKKKKKKKKKKKKMMMMMMKKKKKKKKKKKKKKKKKKKKKKLKKKLAXWWWWWWWWWWWWWWW
WWWWWWWWWWWWWWWWABKKKKKKKKKKKKKKMMMMMKKKKKKKKKKABKKKKKKKKKKKKKMMMMMMKKKKKKKKKKKKKKKKKKKKKKLKKKLAXWWWWWWWWWWWWWWW
WWWWWWWWWWWWWWWWABKKKKKKKKKKKKKMMMMMMKKKKKKKKKKABKKKKKKKKKKKKKMMMMMMKKKKKKKKKKKKKKKKKKKKKKLKKKLAXXWWWWWWWWWWWWWW
WWWWWWWWWWWWWWWWABKKKKKKKKKKKKKMMMMMKKKKKKKKKKKABKKKKKKKKKKKKKMMMMMMKKKKKKKKKKKKKKKKKKKKKKLKKKLAXXWWWWWWWWWWWWWW
WWWWWWWWWWWWWWWWABKKKKKKKKKKKKKMMMMMKKKKKKKKKKKABKKKKKKKKKKKKKMMMMMMMKKKKKKKKKKKKKKKKKKKKKLKKKLAXXWWWWWWWWWWWWWW
WWWWWWWWWWWWWWWWABKKKKKKKKKKKKMMMMMMKKKKKKKKKKKABKKKKKKKKKKKKKMMMMMMMMKKKKKKKKKKKKKKKKKKKKLKKKLAXXWWWWWWWWWWWWWW
WWWWWWWWWWWWWWWWABKKKKKKKKKKKKMMMMMMMKKKKKKKKKKABKKKLKKKKKKKKKKMMMMMMMMKKKKKKKKKKKKKKKKKKKLKKKLAXXWWWWWWWWWWWWWW
WWWWWWWWWWWWWWWWABKKKKKKKKKKKKMMMMMMMKKKKKKKKKKKABKKKKKKKKKKKKKMMMMMMMMMMKKKKKKKKKKKKKKKKKLKKKLAXXWWWWWWWWWWWWWW
WWWWWWWWWWWWWWWWABKKKKKKKKKKKKKMMMMMMKKKKKKKKKKKABKKKKKKKKKKKKKKMMMMMMMMMMMMMKKKKKKKKKKKKLKKKKLAXXWWWWWWWWWWWWWW
WWWWWWWWWWWWWWWWABKKKKKKKKKKKKKMMMMMMMKKKKKKKKKKABKKKLKKKKKKKKKKKKMMMMMMMMMMKKKKKKKKKKKKKLKKKLAXXWWWWWWXXXXXXXXX
WWWWWWWWWWWWWWWWABKKKKKKKKKKKKKMMMMMMMMKKKKKKKKKABKKKKKKKKKKKKKKKKKMMMMMMMKKKKKKKKKKKKKKKLKKKLAXXXXXXXXXXXXXXXXX
WWWWWWWWWWWWWWWWABKKKLKKKKKKKKKKMMMMMMMMMKKKKKKKKABKKKLKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKLKKKKLAXXXXXXXXXXXXXXXXX
WWWWWWWWWWWWWWWWABKKKKKKKKKKKKKKKMMMMMMMMMMMMMKKKABKKKKLKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKLKKKKLAXXXXXXXXXXXXXXXXXX
WWWWWWWWWWWWWWWWWABKKKKKKKKKKKKKKKMMMMMMMMMMMKKKKKABKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKLKKKKLAXXXXXXXXXXXXXXXXXX
WWWWWWWWWWWWWWWWWABKKKLKKKKKKKKKKKKMMMMMMMMKKKKKKKABKKKKLKKKKKKKKKKKKKKKKKKKKKKKKKKKKKLKKKKLAXXXXXXXXXXXXXXXXXXX
WWWWWWWWWWWWWWWWWABKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKABKKKKLKKKKKKKKKKKKKKKKKKKKKKKKKKKLKKKKLAXXXXXXXXXXXXXXXXXXXX
WWWWWWWWWWWWWWWWWWABKKKLKKKKKKKKKKKKKKKKKKKKKKKKKKKKABKKKKLKKKKKKKKKKKKKKKKKKKKKKKKKLKKKKKLAXXXXXXXXXXXXXXXXXXXX
WWWWWWWWWWWWWWWWWWABKKKKLKKKKKKKKKKKKKKKKKKKKKKKKKKKKABKKKKLLKKKKKKKKKKKKKKKKKKKKKKLKKKKKLAXXXXXXXXXXXXXXXXXXXXX
WWWWWWWWWXXXXXXXXXXABKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKABKKKKKKLKKKKKKKKKKKKKKKKKKKLLKKKKKLAXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXABKKKKLKKKKKKKKKKKKKKKKKKKKKKKKKKKKABLKKKKKLLKKKKKKKKKKKKKKKLLKKKKKKLAXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXABKKKKLLKKKKKKKKKKKKKKKKKKKKKKKKKLKAABKKKKKKLLLLKKKKKKKKLLLKKKKKKLLAXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXABKKKKKLKKKKKKKKKKKKKKKKKKKKKKKLKKKXABKKKKKKKKKLLLLLLLLKKKKKKKKLAAXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXABKKKKKLKKKKKKKKKKKKKKKKKKKKLLKKKKKXABLKKKKKKKKKKKKKKKKKKKKKLLAXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXABKKKKKLLKKKKKKKKKKKKKKKKLLKKKKKKLAXAABLLKKKKKKKKKKKKKKKKLLAAXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXABKKKKKKLLLKKKKKKKKKKKLLKKKKKKKLAXXXXAAABLLKKKKKKKKKLLLLAAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXABLKKKKKKKLLLLLLLLLLLKKKKKKKLLAXXXXXXXXAAABLLLLLLLLAAAAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXAABKKKKKKKKKKKKKKKKKKKKKKLLAAXXXXXXXXXXXXAAAAAAAAAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXABLKKKKKKKKKKKKKKKKKKLLAAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXAABLLLKKKKKKKKKKKLLLAAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXVXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAAAABLLLLLLLLLLAAAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXVUVXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAAAAAAAAAAAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXVXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
```

#### pic_silver_table (48 x 28)

Legend: the picture palette (2.3).

```
WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW
WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW
WWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW
WWWWWWWWWWWWWWWWWWWWWWWWWWWAAAAAAAAWWWWWWWWWWWWW
WWWWWWWWWWWWWWWAAAAWWWWWWAABBBBBBBBAWWWWWWWWWWWW
WWWWWWWWWWWWWAABBBBAAAWWABBKKKKKKKKBAWWWWWWWWWWW
WWWWWWWWWWWAABBKKKKBBBAABKKKKKKKKLKKBAWWWWWWWWWW
WWWWWWWWWWABBKKKKKLKKKABKBKKKKKKKKKLKBAWWWWWWWWW
WWWWWWWWWABKKKKKKKKKLKABKKKKKKKKKKKLKKBAWWWWWWWW
WWWWWWWWWABBKKKKKKKKKABKKKKKMKKKKKKKLKLAWWWWWWWW
WWWWWWWWABKKKKKKKKKKKABKKKKMMKKKKKKKKLKBAWWWWWWW
WWWWWWWWABKKKKMKKKKKKABKKKMMKKKKKKKKKLKLAWWWWWWW
WWWWWWWABKKKKMMKKKKKABKLKKMMKKKKKKKKKLKLAWWWWWWW
WWWWWWWABKKKMMMKKKKKKABKKKMMMKKKKKKKKLKLAWWWWWWW
WWWWWWWABKKKMMMKKKKKKABKKKMMMKKKKKKKKLKLAWWWWWWW
WWWWWWWABKKKMMMKKKKKKABKKKKMMMMMMKKKLKKLAWWWWWWX
WWWWWWWABKLKKMMMKKKKKABKLKKKMMMKKKKKLKLAXXXXXXXX
WWWWWWWWABKKKKMMMMMKKKABKLKKKKKKKKKLKKLAXXXXXXXX
WWWWWWWWABKLKKKKMKKKKKABKKLLKKKKKKLKKLAXXXXXXXXX
WXXXXXXXABKKLKKKKKKKKLLABKKKLLLLLLKKLAXXXXXXXXXX
XXXXXXXXXABKKLLKKKKLLKKLABLKKKKKKKLLAXXXXXXXXXXX
XXXXXXXXXXABLKKLLLLKKKLAXAABLLLLLLAAXXXXXXXXXXXX
XXXXXXXXXXXAABLKKKKKLLAXXXXAAAAAAAXXXXXXXXXXXXXX
XXXXXXXXXXXXXAABLLLLAAXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXAAAAAXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
```

#### pic_gold_zoom (112 x 72)

Legend: the picture palette (2.3).

```
TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT
TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT
TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT
TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT
TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT
TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT
TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT
TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT
TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT
TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT
TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT
TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTAAAAAAAAAAAATTTTTTTTTTTTTTTTTTTTTTTTTTTTTT
TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTAANNNNNNNNNNNNAATTTTTTTTTTTTTTTTTTTTTTTTTTTT
TTTTTTTTTTTTTTTTTTTTNTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTAANNOOOOOOOOOOOONNAATTTTTTTTTTTTTTTTTTTTTTTTTT
TTTTTTTTTTTTTTTTTTTNBNTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTANNOOOOOOOOOOOOOOOONNAATTTTTTTTTTTTTTTTTTTTTTTT
TTTTTTTTTTTTTTTTTTTTNTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTAANOOOOOOOOOOOOOOOOOOOONNATTTTTTTNTTTTTTTTTTTTTTT
TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTAAAAAAAAAATTTTTTTTTTTTTTTTTTTANNOOOOOOOOOOOOOOOPOOOOOOONATTTTTNBNTTTTTTTTTTTTTT
TTTTTTTTTTTTTTTTTTTTTTTTTAAAAAAAANNNNNNNNNNAAAAAAAATTTTTTTTTTANOOOOOOOOOOOOOOOOOOOPOOOOOONATTTTTNTTTTTTTTTTTTTTT
TTTTTTTTTTTTTTTTTTTTTAAAANNNNNNNNOOOOOOOOOONNNNNNNNAAAATTTTTANOOOOOOOOOOOOOOOOOOOOOOPOOOOONATTTTTTTTTTTTTTTTTTTT
TTTTTTTTTTTTTTTTTTAAANNNNOOOOOOOONNNNNNNNNOOOOOOOOONNNNAAATTANNOOOOOOOOOOOOOOOOOOOOOOPOOOOONATTTTTTTTTTTTTTTTTTT
TTTTTTTTTTTTTTTTAANNNOOOONNNNNNNNNNNNNNNNNNNNNNNNNOOOOONNNAANNBNOOOOOOOOOOOOOOOOOOOOOOPOOOOPATTTTTTTTTTTTTTTTTTT
TTTTTTTTTTTTTTAANNOOONNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNOOOOANOONOOOOOOOOOOOOOOOOOOOOOOOOPOOOONATTTTTTTTTTTTTTTTTT
TTTTTTTTTTTTTANNOONNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNOANOOOOOOOOOOOOOOOOOOOOOOOOOOOOPOOOONATTTTTTTTTTTTTTTTT
TTTTTTTTTTTTANOOONNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNANOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOPOOOPATTTTTTTTTTTTTTTTT
TTTTTTTTTTTANOONNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNANOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOPOOOONATTTTTTTTTTTTTTTT
TTTTTTTTTTANOOONNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNANOOOOOOOOOOOOOOOOOOPOOOOOOOOOOOOOPOOOPATTTTTTTTTTTTTTTT
TTTTTTTTTTANOONNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNANOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOPOOOONATTTTTTTTTTTTTTT
TTTTTTTTTTANOOONNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNANOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOPOOOPATTTTTTTTTTTTTTT
TTTTTTTTTTTANOOONNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNANOOOOOOOOOPOOOOOOOOPPOOOOOOOOOPOOOOPOOOPATTTTTTTTTTTTTTT
TTTTTTTTTTTANOOOOONNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNANOOOOOOOOOOOOOOOOOOPPPOOOOOOOOOOOOOPOOOPATTTTTTTTTTTTTTT
TTTTTTTTTTTTANPOOOOONNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNANOOOOOOOOOPOOOOOOOPPPPOOOOOOOOOOOOOOPOOONATTTTTTTTTTTTTT
TTTTTTTTTTTTTPANPOOPOOONNNNNNNNNNNNNNNNNNNNNNNNNNNNNNOANOOOOOOOOOOPPOOOOOPPPPPPOOOOOOPOOOOOOPOOOPATTTTTTTTTTTTTT
TTTTTTTTTTTTTAAAANPPOOOOOOOOONNNNNNNNNNNNNNNNNNOOOOOOOANOOOOOOOOOOPPPOOOOPPPPPPPOOOOPPOOOOOOPOOOPATTTTTTTTTTTTTT
TTTTTTTTTTTTANNOOAAANPPOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOPANOOOOOOOOOOPPPPOOPPPPPPPPOOOPPPOOOOOOPOOOPATTTTTTTTTTTTTT
TTTTTTTTTTTANOOOOOOOAAANPPPPPOOOOOOOOOOOOOOOOOOPPPPPPAANOOOOOOOOOOPPPPPPPPPPPPPPPOPPPPOOOOOOPOOOPATTTTTTTTTTTTTT
TTTTTTTTTTTANOOOOOOOOOOAAAAAANPPPPPPPPPPPPPPPPPAAAAAAOANOOOOOOOOOOPPPPPPPPPPPPPPPPPPPPOOOOOOPOOOPATTTTTTTTTTTTTT
TTTTTTTTTTANOOOOOOOOOOOOOOOOOAAAAAAAAAAAAAAAAAAOOOOOOOANOOOOOOOOOOPPPPPPPPPPPPPPPPPPPPOOOOOOPOOOPATTTTTTTTTTTTTT
TTTTTTTTTTANOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOANOOOOOOOOOOPPPOOOOOOOOOOOOOOPPPOOOOOOPOOOPATTTTTTTTTTTTTT
TTTTTTTTTTTANOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOANOOOOOOOOOOPPPOOOOOOOOOOOOOOPPPOOOOOOPOOOPATTTTTTTTTTTTTT
TTTTTTTTTTTANOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOANOOOPOOOOOOPPPPPPPPPPPPPPPPPPPPOOOOOOPOOOPATTTTTTTTTTTTTT
TTTTTTTTTTTTANOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOANOOOOOOOOOOPPPPPPPPPPPPPPPPPPPPOOOOOOPOOOPATTTTTTTTTTTTTT
TTTTTTTTTTTTTPNPPOOPOOPOOPOOPOOPOOPOOPOOPOOPOOPOOPOOPOOANOOOOOOOOOPPPPPPPPPPPPPPPPPPPPOOOOOOPOOOPATTTTTTTTTTTTTT
TTTTTTTTTTTTTTAANPPOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOANOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOPOOOPATTTTTTTTTTTTTTT
TTTTTTTTTTTTAANOAAANPPOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOPANOOOPOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOPOOOPATTTTTTTTTXXXXXX
TTTTTTTTTTTANNOOOOOAAANPPPPOOOOOOOOOOOOOOOOOOOOOOPPPPPAANOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOPOOOPAXXXXXXXXXXXXXXX
TTTTTTTTTTTANOOOOOOOOOAAAAANPPPPPPPPPPPPPPPPPPPPPAAAAAOOANOOOPOOOOOOOOOOOOOOOOOOOOOOOOOOOOPOOOOPAXXXXXXXXXXXXXXX
TTTTTTTTTTANOOOOOOOOOOOOOOOAAAAAAAAAAAAAAAAAAAAAAOOOOOOOANOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOPOOOPAXXXXXXXXXXXXXXXX
TTTTTTTTTTANOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOANOOOPOOOOOOOOOOOOOOOOOOOOOOOOOOPOOOOPAXXXXXXXXXXXXXXXX
TTTTTTTTTXANOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOANOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOPOOOPAXXXXXXXXXXXXXXXXX
XXXXXXXXXXXANOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOANOOOPOOOOOOOOOOOOOOOOOOOOOOOOPOOOOPAXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXANOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOANOOOOPOOOOOOOOOOOOOOOOOOOOOOPOOOOPAXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXPNPPOOPOOPOOPOOPOOPOOPOOPOOPOOPOOPOOPOOPOOPOOPANOOOOPOOOOOOOOOOOOOOOOOOOOPOOOOPAXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXAANPOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOPPANOOOOPOOOOOOOOOOOOOOOOOOPOOOOOPAXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXANNAANPPOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOPPPAAANOOOOOPPOOOOOOOOOOOOOOPPOOOOOPAXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXANOOOOAAANPPPOOOOOOOOOOOOOOOOOOOOOOOOOOPPPPAAAOOOANOOOOOOPPOOOOOOOOOOPPOOOOOOPAXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXANOOOOOOOOAAAANPPPPPPPOOOOOOOOOOPPPPPPPPAAAAOOOOOOOANPOOOOOOPPPPPPPPPPOOOOOOOPAXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXANOOOOOOOOOOOOOAAAAAAAANPPPPPPPPPAAAAAAAAOOOOOOOOOOOOAANOOOOOOOOOOOOOOOOOOOOPPAXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXANOOOOOOOOOOOOOOOOOOOOOAAAAAAAAAAOOOOOOOOOOOOOOOOOOOOOPANPOOOOOOOOOOOOOOOOPPAAXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXANOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOPAAANPOOOOOOOOOOOOPPAAXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXANOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOPAXXXAANPPPPPPPPPPPAAXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXANOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOPAXXXXXAAAAAAAAAAAAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXANOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOPPAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXPANPOOPOOPOOPOOPOOPOOPOOPOOPOOPOOPOOPOOPOOPOOPPPPAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXAANPPOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOPPPAAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXAAANPPPOOOOOOOOOOOOOOOOOOOOOOOOOOOOPPPPAAAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXAAAANPPPPPOOOOOOOOOOOOOOOOPPPPPPAAAAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXAAAAAANPPPPPPPPPPPPPPPAAAAAAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAAAAAAAAAAAAAAAAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
```

#### pic_gold_table (48 x 28)

Legend: the picture palette (2.3).

```
TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT
TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT
TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT
TTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTATTTTTTTTTTTTTTT
TTTTTTTTTTTTTTTTTTTTTTTTTTTTTAAANAAATTTTTTTTTTTT
TTTTTTTTTTTTTTTTTTTTTTTTTTTTANNNONNNAATTTTTTTTTT
TTTTTTTTTTTTTTTTTTTTTTTTTTTANOOOPOOONNATTTTTTTTT
TTTTTTTTTTTTTTTTTTTTTTTTTTANOOOOOOOPOONATTTTTTTT
TTTTTTTTTTTTTTTTTTTTTTTTTANBOOOOOOOOPOPATTTTTTTT
TTTTTTTTTTAAAAAAAAAAAAATANOOOOOOOOOOOPONATTTTTTT
TTTTTTTAAANNNNNNNNNNNNNAANOOOOOOPOOOOPOPATTTTTTT
TTTTTAANNNNNNNNNNNNNNNONANOOOOOOPPOOPPOONATTTTTT
TTTTANNNNNNNNNNNNNNNNNNNANOOOPOPPPOPPOPOPATTTTTT
TTTTANNNNNNNNNNNNNNNNNNANOOOOPPPPPPPPOPOPATTTTTT
TTTTANOONNNNNNNNNNNNNNNANOPOOPPPPPPPPOPOPATTTTTT
TTTTTANPOOOOONNNNNNNOOOOANOOOPPPPPPPPOPOPATTTTTT
TTTTTAAANPPPPOOOOOOOPPPPANOOOPPPPPPPPPOOPATTTTTT
TTTTANOOAAAAANPPPPPPAAAAANOPOOOOOOOOOPOPAXXXXXXX
TTTTANOOOOOOOAAAAAAAOOOOANOOOOOOOOOOOPOPAXXXXXXX
XXXXXANOOOOOOOOOOOOOOOOOOANOPPOOOOOOPOPAXXXXXXXX
XXXXXAANPPPOOOOOOOOOOOPPPAANOOPPOPPPOOPAXXXXXXXX
XXXXANOAAAANPPPPPPPPPPAAAONANOOOPOOOPPAXXXXXXXXX
XXXXANOOOOOAAAAAAAAAAAOOOOOPANPPOPPPAAXXXXXXXXXX
XXXXANPOOOOOOOOOOOOOOOOOOOPAXAAANAAAXXXXXXXXXXXX
XXXXXAANPOOOOOOOOOOOOOOPPPAXXXXXAXXXXXXXXXXXXXXX
XXXXXXXAANPPPPPPPPPPPPPAAAXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXAAAAAAAAAAAAAAXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
```

#### pic_estate_zoom (112 x 72)

Legend: the picture palette (2.3).

```
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCBBBBBCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCBKKKKCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCBKKKKKBCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCBBCBKKKKKKCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCBKKBCBKKKKCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCBKKKKBCBKKCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCBKKKKCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCBKKKCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCBBBCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCBKKCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCBKKKCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCBKKCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAAAACCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCANNACCCAAAACCCCCCCCCCCCCCCCCCCCCAAAEEEEAACCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCANOONACAKKKKACCCCCCCCCCCCCCCCCCCAEEEFFFFEEAACCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCANOOOONAAKLLMACCCCCCCCCCCCCCCCCCAEFFFFFFFFFEEACCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCANOOOOOONAKLLMACCCCCCCCCCCCCCCCCAEFFFFFFFFFFFFEACCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCANOOOOOOOONALLMACCCCCCCCCCCCCCCCAEFFFFFFFFFFFFFGACCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAANOOOOOOOOOONAAMACCCCCCCCCCCCCCCCAEFFFFFFFFFFFFFFEACCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCANNOOOOOOOOOOOONNAACCCCCCCCCCCCCCCAEFFFFFFFFFFFFFFFGACCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCANOOOOOOOOOOOOOOOONACCCCCCCCCCCCCCCAEFFFFFFFFFFFFFFFFEACCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCANOOOOOOOOOOOOOOOOOONACCCCCCCCCCCCCCAEFFFFFFFFFFFFFFFFGACCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCANOOOOOOOOOOOOOOOOOOOONACCCCCCCCCCCCCAEFFFFFFFFFFFFFFFFGACCCCCCCCCCC
CCCCCCCCDDDDDDDDDDDDDDDDDDCCCCCCCCCCCCCCCCCANOOOOOOOOOOOOOOOOOOOOOONACCCCCCCCCCCCAEFFFFFFFFFFFFFFFFGADDCCCCCCCCC
CDDDDDDDFFFFFFFFFFFFFFFFFFDDDDDDCCCCCCCCCAANOOOOOOOOOOOOOOOOOOOOOOOONAACCCCCCCCCCAEFFFFFFFFFFFFFFFGAFFFDDDDDCCCC
DFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFDDDDCCCCANNOOOOOOOOOOOOOOOOOOOOOOOOOONNACCCCCCCDDAEFFFFFFFFFFFFFFFGAFFFFFFFFDDDD
DFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFDDDANOOOOOOOOOOOOOOOOOOOOOOOOOOOOOONACCCDDDFFFAEFFFFFFFFFFFFFFGAFFFFFFFFFFFG
DFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFANPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPNADDFFFFFFAEFFFFFFFFFFFFFGAFFFFFFFFFFFFG
DFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADFFFFFFFFFAEFFFFFFFFFFFGAFFFFFFFFFFFFFG
DFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFABBBBBBBBBBBBBBBBBBBBBBBBBBBBKADFFFFFFFFFFFFAEGFFFFFFFGGAFFFFFFFFFFFFFFG
DFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFABBBBBBBBBBBBBBBBBBBBBBBBBBBBKAFFFFFFFFFFFFFFAAEGGGGGGAAFFFFFFFFFFFFFFFG
DFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFABBBBBBBBBBBBBBBBBBBBBBBBBBBBKAFFFFFFFFFFFFFFFFAAAAAAAFFFFFFFFFFFFFFFFFG
DFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFABBBBOOOBBBBBBBBBBBBBBBBBBBBBKAFFFFFFFFFFFFFFFFFAHIJAFFFFFFFFFFFFFFFFFFG
DFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFABBBBOOOBBBBBBBBBBBBBBBBBBBBBKAFFFFFFFFFFFFFFFFFAHIJAFFFFFFFFFFFFFFFFFFG
DFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFABBBBOOOBBBBBBBBBBBBBBBBBBBBBKAFFFFFFFFFFFFFFFFFAHIJAFFFFFFFFFFFFFFFFFFG
DFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFABBBBBBBBBBBBBBBBBBBBBBBBBBBBKAFFFFFFFFFFFFFFFFFAHIJAFFFFFFFFFFFFFFFFFFG
DFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFABBBBBBBBBBBBBBBBBBBBBBBBBBBBKAFFFFFFFFFFFFFFFFFAHIJAFFFFFFFFFFFFFFFFFFG
DFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFAAAABBBBBBBBBBBBJJJJJJBBBBBBBBBBKAAAAAFFFFFFFFFFFFFAHIJAFFFFFFFFFFFFFFFFFFG
DFFFFFFFFFFFFFFFFFFFFFFFFFFFFFAAAAAAAEEEABBBBBBBBBBBBJJJJJJBBBBBBBBBBKAEEEEAAAAAAAFFFFFFAHIJAFFFFFFFFFFFFFFFFFFG
DFFFFFFFFFFFFFFFFFFFFFFFFAAAAAEEEEEEEFFFABBBBBBBBBBBBJJJJJJBBBBBBBBBBKAFFFFEEEEEEEAAAAAFAHIJAFFFFFFFFFFFFFFFFFFG
DFFFFFFFFFFFFFFFFFFFFAAAAEEEEEFFFFFFFFFFABBBBBBBBBBBBJJJJJJBBBBBBBBBBKAFFFFFFFFFFFEEEEEAAHIJAFFFFFFFFFFFFFFFFFFG
DFFFFFFFFFFFFFFFFAAAAEEEEFFFFFFFFFFFFFFFABBBBBBBBBBBBJJJJJJBBBBBBBBBBKAFFFFFFFFFFFFFFFFEAHIJAAAFFFFFFFFFFFFFFFFG
DFFFFFFFFFFFFFAAAEEEEFFFFFFFFFFFFFFFFFFFABBBBBBBBBBBBJJJJJJBBBBBBBBBBKAFFFFFFFFFFFFFFFFFAHJJAEEAAAFFFFFFFFFFFFFG
DFFFFFFFFFFAAAEEEFFFFFFFFFFFFFFFFFFFFFFFABBBBBBBBBBBBJJJJJJBBBBBBBBBBKAFFFFFFFFFFFFFFFFFFAAAFFFEEEAAAFFFFFFFFFFG
DFFFFFFFFAAEEEFFFFFFFFFFFFFFFFFFFFFFFFFFABBBBBBBBBBBBJJJJJJBBBBBBBBBBKAFFFFFFFFFFFFFFFFFFFFFFFFFFFEEEAAFFFFFFFFG
DFFFFFAAAEEFFJJFFFJJFFFJJFFFJJFFFJJFFFFFABKKKKKKKKKKKJJJJJJKKKKKKKKKKKAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEEAAAFFFFFG
DFFFAAEEEFFFFJJFFFJJFFFJJFFFJJFFFJJFFFFFFAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEEEAAFFFG
DFAAEEFFFFFFFJJJJJJJJJJJJJJJJJJJJJJFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEEAAFG
AAEEFFFFFFFFFJJFFFJJFFFJJFFFJJFFFJJFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEEAA
EEFFFFFFFFFFFJJJJJJJJJJJJJJJJJJJJJJFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEE
EFFFFFFFFFFFFJJFFFJJFFFJJFFFJJFFFJJFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFGGGFGGGFGGGFGGGFGGGFGGGFGGGFGGGFGGGFGGGFGGGFGGGFGGGFGGGFGGGFGGGFGGGFGGGFGGGFGGGFGGGFGGGFGGGFGGGFGGGFGGGFGGGFGG
```

#### pic_estate_table (48 x 28)

Legend: the picture palette (2.3).

```
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCAACCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCAAAAKKACCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCANNNNAMACCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCANOOOONAACCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCANOOOOOONACCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCAANOOOOOOOONAACCCCCCCCCCCCCCCCC
DDDDDDDDDDDDDDDDANNPPPPPPPPPPNNACDDDDDDDDDDDDDDD
DFFFFFFFFFFFFFFFAAAAAAAAAAAAAAADDFFFFFFFFFFFFFFG
DFFFFFFFFFFFFFFFABBBBBBBBBBBBKAFFFFFFFFFFFFFFFFG
DFFFFFFFFFFFFFFFABBBBBBBBBBBBKAFFFFFFFFFFFFFFFFG
DFFFFFFFFFFFFAAAABBBBBBJJBBBBKAAAAAFFFFFFFFFFFFG
DFFFFFFFAAAAAEEEABBBBBBJJBBBBKAEEEEAAAAAFFFFFFFG
DFFFFJAAJEEJEFJFABBBBBBJJBBBBKAFFFFEEEEEAAAFFFFG
DFAAAJJJJJJJJJJFABKKKKKJJKKKKKAFFFFFFFFFEEEAAAFG
AAEEEJFFJFFJFFJFFAAAAAAAAAAAAAFFFFFFFFFFFFFEEEAA
EEFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEE
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGG
```

#### pic_duchy_zoom (112 x 72)

Legend: the picture palette (2.3).

```
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCASSSCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCASSSSSSSSSCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCASSSSSSSSSCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCASSSCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCACCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCACCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCAACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAACCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCAQQACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAQQACCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCAQTACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAQTACCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCAQSSQACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAQSSQACCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCAQSSTACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAQSSTACCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCAQSSSSQACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAQSSSSQACCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCAQSSSSTACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAQSSSSTACCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCAQSSSSSTACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAQSSSSSTACCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCAQSSSSSSQACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAQSSSSSSQACCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCAQSSSSSSSTACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAQSSSSSSSTACCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCAQSSSSSSSSQACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAQSSSSSSSSQACCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCAQSSSSSSSSSTACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAQSSSSSSSSSTACCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCAQSSSSSSSSSSQACCCCCCCCCCCCCCCCCCCAAAACCCCCCCCCCCCCCCCCCCAQSSSSSSSSSSQACCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCAQSSSSSSSSSSTACCCCCCCCCCCCCCCCCCAQQQQACCCCCCCCCCCCCCCCCCAQSSSSSSSSSSTACCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCAQTTTTTTTTTTTTACCCCCCCCCCCCCCCCAAQSSSSQAACCCCCCCCCCCCCCCAQTTTTTTTTTTTTACCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCAAAAAAAAAAAAACCCCCCCCCCCCCCCAAQQSSSSSSQQAACCCCCCCCCCCCCCAAAAAAAAAAAAACCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLMACCCCCCCCCCCCCAAQQSSSSSSSSSSQQAACCCCCCCCCCCCAKLLLLLLLLLMACCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLMACCCCCCCCCCCAAQQSSSSSSSSSSSSSSQQAACCCCCCCCCCAKLLLLLLLLLMACCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLMACCCCCCCCCAAQQSSSSSSSSSSSSSSSSSSQQAACCCCCCCCAKLLLLLLLLLMACCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLMACCCCCCCAAQQSSSSSSSSSSSSSSSSSSSSSSQQAACCCCCCAKLLLLLLLLLMACCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLMACCCCCAAQQSSSSSSSSSSSSSSSSSSSSSSSSSSQQAACCCCAKLLLLLLLLLMACCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLMACCCAAQQSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSQQAACCAKLLLLLLLLLMACCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLMACAAQQSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSQQAAAKLLLLLLLLLMACCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLMAAQQSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSQQAALLLLLLLLLMACCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCAKLLLLXXXLLAQQTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTQQALLXXXLLLMACCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCAKLLLLXXXLLAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAALLLXXXLLLMACCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCDDDDDDAKLLLLXXXLLAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMALLLXXXLLLMACCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCDDDDDDFFFFFFAKLLLLXXXLLAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMALLLXXXLLLMADDDDCCCCCCCCCCCCCCCCCC
CCCCCCDDDFFFFFFFFFFFFAKLLLLXXXLLAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMALLLXXXLLLMAFFFFDDDDCCCCCCCCCCCCCC
CCCDDDFFFFFFFFFFFFFFFAKLLLLLLLLLAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMALLLLLLLLLMAFFFFFFFFDDDCCCCCCCCCCC
CDDFFFFFFFFFFFFFFFFFFAKLLLLLLLLLAKLLLLLOOOOLLLLLLLLXXXXLLLLLLLLOOOOLLLLLLLLLLMALLLLLLLLLMAFFFFFFFFFFFDDDCCCCCCCC
DFFFFFFFFFFFFFFFFFFFFAKLLLLLLLLLAKLLLLLOOOOLLLLLLLLXXXXLLLLLLLLOOOOLLLLLLLLLLMALLLLLLLLLMAFFFFFFFFFFFFFFDDCCCCCC
DFFFFFFFFFFFFFFFFFFFFAKLLLLLLLLLAKLLLLLOOOOLLLLLLLLXXXXXXLLLLLLOOOOLLLLLLLLLLMALLLLLLLLLMAFFFFFFFFFFFFFFFFDCCCCC
DFFFFFFFFFFFFFFFFFFFFAKLLLLLLLLLAKLLLLLOOOOLLLLLLLLXXXXXXXXLLLLOOOOLLLLLLLLLLMALLLLLLLLLMAFFFFFFFFFFFFFFFFFDDCCC
DFFFFFFFFFFFFFFFFFFFFAKLLLLLLLLLAKLLLLLOOOOLLLLLLLLXXXXXXXXXLLLOOOOLLLLLLLLLLMALLLLLLLLLMAFFFFFFFFFFFFFFFFFFFDCC
DFFFFFFFFFFFFFFFFFFFFAKLLLLLLLLLAKLLLLLOOOOLLLLLLLLXXXXXXXXXXLLOOOOLLLLLLLLLLMALLLLLLLLLMAFFFFFFFFFFFFFFFFFFFFDC
DFFFFFFFFFFFFFFFFFFFFAKLLLLLLLLLAKLLLLLLLLLLLLLLLLLXXXXXXXXXXLLLLLLLLLLLLLLLLMALLLLLLLLLMAFFFFFFFFFFFFFFFFFFFFGC
DFFFFFFFFFFFFFFFFFFFFAKLLLLLLLLLAKLLLLLLLLLLLLLLLLLXXXXXXXXXXLLLLLLLLLLLLLLLLMALLLLLLLLLMAFFFFFFFFFFFFFFFFFFFFFD
DFFFFFFFFFFFFFFFFFFFFAKLLLLLLLLLAKLLLLLLLLLLLLLLLLLXXXXXXXXXLLLLLLLLLLLLLLLLLMALLLLLLLLLMAFFFFFFFFFFFFFFFFFFFFFG
DFFFFFFFFFFFFFFFFFFFFAKLLLLLLLLLAKLLLLLLLLLLLLLLLLLXXXXXXXXXLLLLLLLLLLLLLLLLLMALLLLLLLLLMAFFFFFFFFFFFFFFFFFFFFFG
DFFFFFFFFFFFFFFFFFFFFAKLLLLLLLLLAKLLLLLLLLLLLLLLLLLXXXLXXXLXLLLLLLLLLLLLLLLLLMALLLLLLLLLMAFFFFFFFFFFFFFFFFFFFFFG
DFFFFFFFFFFFFFFFFFFFFAKLLLLLLLLLAKLLLLLLLLLLLLLLLLLXXLXXXLXXLLLLLLLLLLLLLLLLLMALLLLLLLLLMAFFFFFFFFFFFFFFFFFFFFFG
DFFFFFFFFFFFFFFFFFFFFAKLLLLLLLLLAKLLLLLLLLLLLLLLLLLXLXXXLXXXLLLLLLLLLLLLLLLLLMALLLLLLLLLMAFFFFFFFFFFFFFFFFFFFFFG
DFFFFFFFFFFFFFFFFFFFFAKLLLLLLLLLAKLLLLLLLLLLLLLLLLLLXXXLXXXLLLLLLLLLLLLLLLLLLMALLLLLLLLLMAFFFFFFFFFFFFFFFFFFFFFG
DFFFFFFFFFFFFFFFFFFFFAKLLLLLLLLLAKLLLLLLLLLLLLLLLLLXXXLXXXLXLLLLLLLLLLLLLLLLLMALLLLLLLLLMAFFFFFFFFFFFFFFFFFFFFFG
DFFFFFFFFFFFFFFFFFFFFAKLLLLLLLLLAKLLLLLLLLLLLLLLLLLXXLXXXLXXLLLLLLLLLLLLLLLLLMALLLLLLLLLMAFFFFFFFFFFFFFFFFFFFFFG
DFFFFFFFFFFFFFFFFFFFFAKLLLLLLLLLAKLLLLLLLLLLLLLLLLLXLXXXLXXXLLLLLLLLLLLLLLLLLMALLLLLLLLLMAFFFFFFFFFFFFFFFFFFFFFG
DFFFFFFFFFFFFFFFFFFFFAKLLLLLLLLLAKLLLLLLLLLLLLLLLLLLXXXLXXXLLLLLLLLLLLLLLLLLLMALLLLLLLLLMAFFFFFFFFFFFFFFFFFFFFFG
DFFFFFFFFFFFFFFFFFFFFAKLLLLLLLLLAKLLLLLLLLLLLLLLLLLXXXLXXXLXLLLLLLLLLLLLLLLLLMALLLLLLLLLMAFFFFFFFFFFFFFFFFFFFFFG
DFFFFFFFFFFFFFFFFFFFFAKLLLLLLLLLAKLLLLLLLLLLLLLLLLLXXLXXXLXXLLLLLLLLLLLLLLLLLMALLLLLLLLLMAFFFFFFFFFFFFFFFFFFFFFG
AAAAAAAAAAAAAAAAAAAAAAKMMMMMMMMMAKMMMMMMMMMMMMMMMMMXXXXXXXXXMMMMMMMMMMMMMMMMMMAMMMMMMMMMMAAAAAAAAAAAAAAAAAAAAAAA
EEEEEEEEEEEEEEEEEEEEEEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEEEEEEEEEEEEEEEEEEEEEEE
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGG
```

#### pic_duchy_table (48 x 28)

Legend: the picture palette (2.3).

```
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCACCCCCCCCCCCCCCCCCCCCCCCACCCCCCCCCCC
CCCCCCCCCCCAQACCCCCCCCCCCCCCCCCCCCCAQACCCCCCCCCC
CCCCCCCCCCAQTACCCCCCCCCCCCCCCCCCCCAQTACCCCCCCCCC
CCCCCCCCCAQSSQACCCCCCCCCCCCCCCCCCAQSSQACCCCCCCCC
CCCCCCCCCAQSSTACCCCCCCCCCCCCCCCCCAQSSTACCCCCCCCC
CCCCCCCCAQSSSSQACCCCCCCCCCCCCCCCAQSSSSQACCCCCCCC
CCCCCCCAQTTTTTTACCCCCAAAAAACCCCAQTTTTTTACCCCCCCC
CCCCCCCCAAAAAAACCCCAAQQQQQQAACCCAAAAAAACCCCCCCCC
CCCCCCCCAKLLLMACCAAQQSSSSSSQQAACAKLLLMACCCCCCCCC
CCCCCCCCAKLLLMAAAQQSSSSSSSSSSQQAAKLLLMACCCCCCCCC
CCCCCCCCAKLLLAAQQTTTTTTTTTTTTTTQQALLLMACCCCCCCCC
CCCCCCCCAKLLLAKAAAAAAAAAAAAAAAAAAALLLMACCCCCCCCC
CCCCCCCCAKLLLAKLLLLLLLLLLLLLLLLLMALLLMACCCCCCCCC
CCDDDDDDAKLLLAKLLLLLLLLLLLLLLLLLMALLLMADDDDCCCCC
DDFFFFFFAKLLLAKLLLLLLLXXXXLLLLLLMALLLMAFFFFDDDCC
DFFFFFFFAKLLLAKLLLLLLXXXXXLLLLLLMALLLMAFFFFFFFDC
DFFFFFFFAKLLLAKLLLLLLXXXXXLLLLLLMALLLMAFFFFFFFFD
DFFFFFFFAKLLLAKLLLLLLXXXXXLLLLLLMALLLMAFFFFFFFFG
DFFFFFFFAKLLLAKLLLLLLXXXXXLLLLLLMALLLMAFFFFFFFFG
DFFFFFFFAKLLLAKLLLLLLXXXXXLLLLLLMALLLMAFFFFFFFFG
AAAAAAAAAKMMMAKMMMMMMXXXXXMMMMMMMAMMMMAAAAAAAAAA
EEEEEEEEEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEEEEEEEEEE
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGG
```

#### pic_province_zoom (112 x 72)

Legend: the picture palette (2.3).

```
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAQQACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAQSSQACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAQSSSSQACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAQSSSSSSQACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAQSSSSSSSSQACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCKCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAQSSSSSSSSSSQACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAQSSSSSSSSSSSSQACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCKCCCCCCCKAOOOCCCCCCCCCCCCCCCCCCCCCCCCAQSSSSSSSSSSSSSSQACCCCCCCCCCCCCCCCCCCCCCCCCCAOOOCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCAOOOOOOCCCCCCCCCCCCCCCCCCCCAQSSSSSSSSSSSSSSSSQACCCCCCCCCCCCCCCCCCCCCCCCCAOOOOOCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCAOOOOOOOOCCCCCCCCCCCCCCCCAAQSSSSSSSSSSSSSSSSSSQACCCCCCCCCCCCCCCCCKCCCCCCAOOOOOOOOCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCAOOOOOOCCCCCCCCCCCCCCCCCAAQTTTTTTTTTTTTTTTTTTTTQACCCCCCCCCCCCCCCCCCCCCCCAOOOOOOCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCAOOOCCCCCCCCCCCCCCCCCCCCAKAAAAAAAAAAAAAAAAAAAAAAACCCCCCCCCCCCKCCCCCCCKCCAOOOCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCAOCCCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLLLLLLLLLMACCCCCCCCCCCCCCCCCCCCCCCACCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCACCCCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLLLLLLLLLMACCCCCCCCCCCCCCCCCCCCCCCACCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCACCCCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLLLLLLLLLMACCCCCCCCCCCCCCCCCCCCCCCACCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCACCCCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLLLLLLLLLMACCCCCCCCCCCCCCCCCCCCCCCACCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCAAACCAAACCAAACCCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLLLLLLLLLMACCCCCCCCCCCCCCCCCAAACCAAACCAAACCCCCCCCCCCCCC
CCCCCCCCCCCCAKKKAAKAKAAKKKACCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLLLLLLLLLMACCCCCCCCCCCCCCCCAKKKAAKAKAAKKKACCCCCCCCCCCCC
CCCCCCCCCCCCAKLMAAKLMAAKLMACCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLLLLLLLLLMACCCCCCCCCCCCCCCCAKLMAAKLMAAKLMACCCCCCCCCCCCC
CCCCCCCCCCCCAKLMAAKLMAAKLMACCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLLLLLLLLLMACCCCCCCCCCCCCCCCAKLMAAKLMAAKLMACCCCCCCCCCCCC
CCCCCCCCCCCCAKMMAAKMMAAKMMACCCCCCCCCCCCCCCCAKLLLLLLLLLLOOOLLLLLLLLMACCCCCCCCCCCCCCCCAKMMAAKMMAAKMMACCCCCCCCCCCCC
CCCCCCCCCCCCAAAALLAAALLAAAACCCCCCCCCCCCCCCCAKLLLLLLLLLLOOOLLLLLLLLMACCCCCCCCCCCCCCCCAAAALLAAALLAAAACCCCCCCCCCCCC
CCCCCCCCCCCCAKLLLLLLLLLLLMACCCCCCCCCCCCCCCCAKLLLLLLLLLLOOOLLLLLLLLMACCCCCCCCCCCCCCCCAKLLLLLLLLLLLMACCCCCCCCCCCCC
CCCCCCCCCCCCAKLLLLLLLLLLLMACCCCCCCCCCCCCCCCAKLLLLLLLLLLOOOLLLLLLLLMACCCCCCCCCCCCCCCCAKLLLLLLLLLLLMACCCCCCCCCCCCC
CCCCCCCCCCCCAKLLLLLLLLLLLMACCCCCCCCCCCCCCCCAKLLLLLLLLLLOOOLLLLLLLLMACCCCCCCCCCCCCCCCAKLLLLLLLLLLLMACCCCCCCCCCCCC
CCCCCCCCCCCCAKLLLLLLLLLLLMACCCCCCCCCCCCCCCCAKLLLLLLLLLLOOOLLLLLLLLMACCCCCCCCCCCCCCCCAKLLLLLLLLLLLMACCCCCCCCCCCCC
CCCCDDDDDDDDAKLLLLLLLLLLLMACCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLLLLLLLLLMACCCCCCCCCCCCCCCCAKLLLLLLLLLLLMADDDDDDDDDCCCC
DDDDFFFFFFFFAKLLLLLLLLLLLMACCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLLLLLLLLLMACCCCCCCCCCCCCCCCAKLLLLLLLLLLLMAFFFFFFFFFDDDD
DFFFFFFFFFFFAKLLLLLLLLLLLMADCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLLLLLLLLLMACCCCCCCCCCCCCCCCAKLLLLLLLLLLLMAFFFFFFFFFFFFG
DFFFFFFFFFFFAKLLLLLLLLLLLMAFDDCCCCCCCCCCCCCAKLLLLLLLLLLLLLLLLLLLLLMACCCCCCCCCCCCCCDDAKLLLLLLLLLLLMAFFFFFFFFFFFFG
DFFFFFFFFFFFAKLLLLLLLLLLLMAFFFDDAAAAAACCCCCAKLLLLLLLLLLLLLLLLLLLLLMAAAAAAACCCCCCAAAAAKLLLLLLLLLLLMAFFFFFFFFFFFFG
DFFFFFFFFFFFAKLLLLLLLLLLLMAFFFFAKKKKKKACCCCAKLLLLLLLLLLLLLLLLLLLLLMAKKKKKKACCCDAKKKKAKLLLLLLLLLLLMAFFFFFFFFFFFFG
DFFFFFFFFFFFAKLLLLLLLLLLLMAFFFFAKLLLLMACCCCAKLLLLLLLLLLLLLLLLLLLLLMAKLLLLMACCDFAKLLLAKLLLLLLLLLLLMAFFFFFFFFFFFFG
DFFFFFFFFFFFAKLLLLLLLLLLLMAFFFFAKLLLLMACCCCAKLLLLLLLLLLLLLLLLLLLLLMAKLLLLMADDFFAKLLLAKLLLLLLLLLLLMAFFFFFFFFFFFFG
DFFFFFFFFFFFAKLLLLLLLLLLLMAAAAAAKLLLLMAAAAAAKLLLLLLLLLLLLLLLLLLLLLMAKLLLLMAAAAAAKLLLAKLLLLLLLLLLLMAFFFFFFFFFFFFG
DFFFFFFFFFFFAKLLLLLLLLLLLMAKKKKAKMMMMMAKKKKAKLLLLLLLLLLLLLLLLLLLLLMAKMMMMMAKKKKAKMMMAKLLLLLLLLLLLMAFFFFFFFFFFFFG
DFFFFFFFFFFFAKLLLLLLLLLLLMALLLLLAAAAAALLLLLAKLLLLLLLLLLLLLLLLLLLLLMAAAAAAALLLLLLAAAAAKLLLLLLLLLLLMAFFFFFFFFFFFFG
DFFFFFFFFFFFAKLLLLLLLLLLLMALLLLLLLLLLLLLLLLAKLLLLLLLLLLLLLLLLLLLLLMALLLLLLLLLLLLLLLLAKLLLLLLLLLLLMAFFFFFFFFFFFFG
DFFFFFFFFFFFAKLLLLLLLLLLLMALLLLLLLLLLLLLLLLAKLLLLLLLLLXXXXLLLLLLLLMALLLLLLLLLLLLLLLLAKLLLLLLLLLLLMAFFFFFFFFFFFFG
DFFFFFFFFFFFAKLLLLLLLLLLLMALLLLLLLLLLLLLLLLAKLLLLLLLLXXXXXXLLLLLLLMALLLLLLLLLLLLLLLLAKLLLLLLLLLLLMAFFFFFFFFFFFFG
DFFFFFFFFFFFAKLLLLLLLLLLLMALLLLLLLLLLLLLLLLAKLLLLLLLXXXXXXXXLLLLLLMALLLLLLLLLLLLLLLLAKLLLLLLLLLLLMAFFFFFFFFFFFFG
DFFFFFFFFFFFAKLLLLLLLLLLLMALLLLLLLLLLLLLLLLAKLLLLLLLXXXXXXXXLLLLLLMALLLLLLLLLLLLLLLLAKLLLLLLLLLLLMAFFFFFFFFFFFFG
DFFFFFFFFFFFAKLLLLLLLLLLLMALLLLLLLLLLLLLLLLAKLLLLLLXXXXXXXXXLLLLLLMALLLLLLLLLLLLLLLLAKLLLLLLLLLLLMAFFFFFFFFFFFFG
DFFFFFFFFFFFAKLLLLLLLLLLLMALLLLLLLLLLLLLLLLALLLLLLLXXXXXXXXXLLLLLLMALLLLLLLLLLLLLLLLLKLLLLLLLLLLLMAFFFFFFFFFFFFG
DFFFFFFFFFFFAKLLLLLLLLLLLMALLLLLLLLLLLLLLLLLKLLLLLLXXXXXXXXXLLLLLLMALLLLLLLLLLLLLLLLAKLLLLLLLLLLLMAFFFFFFFFFFFFG
DFFFFFFFFFFFAKLLLLLLLLLLLMLLLLLLLLLLLLLLLLLAKLLLLLLXXXXXXXXXLLLLLLMALLLLLLLLLLLLLLLLAKLLLLLLLLLLLMAFFFFFFFFFFFFG
DFFFFFFFFFFFAKLLLLLLLLLLLLALLLLLLLLLLLLLLLLAKLLLLLLXXXXXXXXXLLLLLLMALLLLLLLLLLLLLLLLALLLLLLLLLLLLMAFFFFFFFFFFFFG
DFFFFFFFFFFFAKLLLLLLLLLLLMALLLLLLLLLLLLLLLLALLLLLLLXXXXXXXXXLLLLLLMALLLLLLLLLLLLLLLLLKLLLLLLLLLLLMAFFFFFFFFFFFFG
DFFFFFFFFFFFAKLLLLLLLLLLLMALLLLLLLLLLLLLLLLLKLLLLLLXXXXXXXXXLLLLLLMALLLLLLLLLLLLLLLLAKLLLLLLLLLLLMAFFFFFFFFFFFFG
DFFFFFFFFFFFAKLLLLLLLLLLLMLLLLLLLLLLLLLLLLLAKLLLLLLXXXXXXXXXLLLLLLMALLLLLLLLLLLLLLLLAKLLLLLLLLLLLMAFFFFFFFFFFFFG
DFFFFFFFFFFFAKLLLLLLLLLLLLALLLLLLLLLLLLLLLLAKLLLLLLXXXXXXXXXLLLLLLMALLLLLLLLLLLLLLLLALLLLLLLLLLLLMAFFFFFFFFFFFFG
DFFFFFFFFFFFAKLLLLLLLLLLLMALLLLLLLLLLLLLLLLALLLLLLLXXXXXXXXXLLLLLLMALLLLLLLLLLLLLLLLLKLLLLLLLLLLLMAFFFFFFFFFFFFG
DFFFFFFFFFFFAKLLLLLLLLLLLMALLLLLLLLLLLLLLLLLKLLLLLLXXXXXXXXXLLLLLLMALLLLLLLLLLLLLLLLAKLLLLLLLLLLLMAFFFFFFFFFFFFG
DFFFFFFFFFFFAKLLLLLLLLLLLMLLLLLLLLLLLLLLLLLAKLLLLLLXXXXXXXXXLLLLLLMALLLLLLLLLLLLLLLLAKLLLLLLLLLLLMAFFFFFFFFFFFFG
DFFFFFFFFFFFAKLLLLLLLLLLLLALLLLLLLLLLLLLLLLAKLLLLLLXXXXXXXXXLLLLLLMALLLLLLLLLLLLLLLLALLLLLLLLLLLLMAAFFFFFFFFFFFG
DFFFFFFFFAAAAKMMMMMMMMMMMMAMMMMMMMMMMMMMMMMAKMMMMMMXXXXXXXXXMMMMMMMAMMMMMMMMMMMMMMMMAKMMMMMMMMMMMMAEAAAFFFFFFFFG
DFFFFFAAAEEEFAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFFEEEAAAFFFFFG
DFFFAAEEEFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEEEAAFFFG
DFAAEEFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEEAAFG
AAEEFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEEAA
EEFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEE
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGG
```

#### pic_province_table (48 x 28)

Legend: the picture palette (2.3).

```
CCCCCCCCCCCCCCCCCCCCCCCAACCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCAAQQACCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCAQQSSQAACCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCAQSSSSSQQACCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCAQTTTTTTTTQACCCCCCCCCCCCCCCCCC
CCCCCAACAACCCCCCCCAAAAAAAAAAACCCCCCCAACAACCCCCCC
CCCCAKKAKKACCCCCCCAKLLLLLLLMACCCCCCAKKAKKACCCCCC
CCCCAKMAKMACCCCCCCAKLLLLLLLMACCCCCCAKMAKMACCCCCC
CCCCAKMAKMAACCCCCCAKLLLLLLLMACCCCCCAKMAKMAACCCCC
CCCCAAALAAMACCCCCCAKLLLLLLLMACCCCCCAAALAAMACCCCC
CCCCAKLLLLMACCCCCCAKLLLLOLLMACCCCCCAKLLLLMACCCCC
CCCCAKLLLLMACCAAACAKLLLLLLLMACCCAAAAKLLLLMACCCCC
DDDDAKLLLLMACAKKKAAKLLLLLLLMAACAKKKAKLLLLMADDDDD
DFFFAKLLLLMAAAKLMAAKLLLLLLLMAAAAKLMAKLLLLMAFFFFG
DFFFAKLLLLMAKAKMMAAKLLLLLLLMAAKAKMMAKLLLLMAFFFFG
DFFFAKLLLLMALLAAALAKLLLXXLLMALLLAAAAKLLLLMAFFFFG
DFFFAKLLLLMALLLLLLAKLLXXXXLMALLLLLLAKLLLLMAFFFFG
DFFFAKLLLLMALLLLLLAKLLXXXXLMALLLLLLAKLLLLMAFFFFG
DFFFAKLLLLMALLLLLLAKLLXXXLLMALLLLLLAKLLLLMAFFFFG
DFFFAKLLLLMALLLLLLAKLLXXXLLMALLLLLLAKLLLLMAFFFFG
DFFFAKLLLLMALLLLLLAKLLXXXLLMALLLLLLAKLLLLMAFFFFG
DFFFAKMMMMMAMMMMMMAKMMXXXMMMAMMMMMMAKMMMMMAAFFFG
DAAAEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEEAAAG
AEEEFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEEEA
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFE
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGG
```

#### pic_curse_zoom (112 x 72)

Legend: the picture palette (2.3).

```
XMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXM
MXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXAAAAAAAAAXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMX
XMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMAAAAKKKKKKKKKAAAAMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXM
MXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMAAAKKKKLLLLLLLLLKKKKAAXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMX
XMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXAAKKKLLLLLLLLLLLLLLLLLKKAAMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXM
MXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXAKKLLLLLLLLLLLLLLLLLLLLLLKKAAXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMX
XMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXAKLLLLLLLLLLLLLLLLLLLLLLLLLLKKAXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXM
MXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLKAXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMX
XMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLKAXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXM
MXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLKAXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMX
XMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXAAAAAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMAMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXM
MXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXAAAKKKKKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLKAMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMX
XMXMXMXMXMXMXMXMXMXMXMXMXMXMXMAAKKKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMAAAXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXM
MXMXMXMXMXMXMXMXMXMXMXMXMXMXMAKKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLKKKAAAXMXMXMXMXMXMXMXMXMXMXMXMXMXMX
XMXMXMXMXMXMXMXMXMXMXMXMXMXMAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLKKKAAMXMXMXMXMXMXMXMXMXMXMXMXMXM
MXMXMXMXMXMXMXMXMXMXMXMXMXMAKLLLLLLLLLLLLLLLAALLLLLLLLLLLLLLLLLLLLLAALLLLLLLLLLLLLLKKAMXMXMXMXMXMXMXMXMXMXMXMXMX
XMXMXMXMXMXMXMXMXMXMXMXMXMAKLLLLLLLLLLLLLLLLLLAAALLLLLLLLLLLLLLLAAALLLLLLLLLLLLLLLLLLKAMXMXMXMXMXMXMXMXMXMXMXMXM
MXMXMXMXMXMXMXMXMXMXMXMXMAKLLLLLLLLLLLLLLLLLLLLLLAAALLLLLLLLLAAALLLLLLLLLLLLLLLLLLLLLLKAMXMXMXMXMXMXMXMXMXMXMXMX
XMXMXMXMXMXMXMXMXMXMXMXMXAKLLLLLLLLLLLLLLLLLLLAAAALLLLLLLLLLLLAAAALLLLLLLLLLLLLLLLLLLLLKAMXMXMXMXMXMXMXMXMXMXMXM
MXMXMXMXMXMXMXMXMXMXMXMXMAKLLLLLLLLLLLLLLLLLLLAAAALLLLLLLLLLLLAAAALLLLLLLLLLLLLLLLLLLLLMAXMXMXMXMXMXMXMXMXMXMXMX
XMXMXMXMXMXMXMXMXMXMXMXMXAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMAMXMXMXMXMXMXMXMXMXMXMXM
MXMXMXMXMXMXMXMXMXMXMXMXMAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMAXMXMXMXMXMXMXMXMXMXMXMX
XMXMXMXMXMXMXMXMXMXMXMXMXAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMAMXMXMXMXMXMXMXMXMXMXMXM
MXMXMXMXMXMXMXMXMXMXMXMXMXAKLLLLLLLLLLLLLLLLLLLLLLLLLAAAAAALLLLLLLLLLLLLLLLLLLLLLLLLLLLMAXMXMXMXMXMXMXMXMXMXMXMX
XMXMXMXMXMXMXMXMXMXMXMXMXMAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMAMXMXMXMXMXMXMXMXMXMXMXM
MXMXMXMXMXMXMXMXMXMXMXMXMXMAKMLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMAMXMXMXMXMXMXMXMXMXMXMXMX
XMXMXMXMXMXMXMXMXMXMXMXMXMXMAAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLAAAAAALLLLLMAMXMXMXMXMXMXMXMXMXMXMXMXM
MXMXMXMXMXMXMXMXMXMXMXMXMXMXMXAKMMLLLLLLLLLLLLLMMMMMMMMMMMMMMMMMMMMLLLLLLANNNNNNALLMMAMXMXMXMXMXMXMXMXMXMXMXMXMX
XMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXAAAKMMMMLLMMMMMMAAAAAAAAAAAAAAAAAAAAKMMLLLANNNNOAMMMAAMXMXMXMXMXMXMXMXMXMXMXMXMXM
MXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXAAAAAKMAAAAAAXMXMXMXMXMXMXMXMXMXMAAAKMANNNNNOAAAAXMXMXMXMXMXMXMXMXMXMXMXMXMXMX
XMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXAAMXMXMXMXMXMXMXMXMXMXMXMXMXMXMAAANNNNOAAXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXM
MXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMANNNNNOAXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMX
UMXMXMXUXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMXMUMXMXMXMXMXMXMXMXANNNNOAXMXMXMXMXMXMXMXMXMXMXMXMXUXMXMUMXM
UXMXMXMUMXMXMXMXMXUXMXMXMUMXMXMXMXMXMXMXMXMXMXMXMXMXMXUXMXMXMXMXMXMXMXMANNNNOAMXMXMXMXMXMXMXMXMXMXMXMXMUMXMXUXMX
XMXMXMXMXMXMXMXMXMUMXMXMXUXMXMXMXMXMUMXMXMXUXMXMXMXMXMXMXMXMXMXMXMXMXMANNNNOAAAAXMXMXMXMXMUMXMXMXMXMXMXMXMXMXMXM
MXMXMXMUMXMXUXMXMXMXMXMXMXMXMXMXMXMXUXMXMXMUMXMXMXMXMXUXMXMXMUMXMXMXMXANNNNNNNNNAXMXMXMXMXUXMXMXMXMXMXMXMXMXUXMX
MMMMMMMUMMMMUMMMMMMMMMMMMUMMMMUMMMMMMMMMMMMMMMMMMMMMMMUMMMMMMUMMMMMMMANOOONNNNNOAMMMMMMMMMMMMMMMMMMMMMMMMMMMUMMM
MMMMMMMMMMMMMMMMMMMMMMMMMUMMMMUMMMMMMMMMMMMUMMMMUMMMMMMMMMMMMMMMMMMMMMAAAANNNNOAMMMMMMMMMMUMMMMMMUMMMMMMMMMMMMMM
MMMMMMMMMMMMUMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMUMMMMUMMMMMMMMMMMMUMMMMUMMMMMMANNNOAMMMMMMMMMMMUMMMMMMUMMMMMMMMMMUMMM
MMMMMMMMMMMMUMMMMMMMMMMMMMMMMMUMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMUMMMMUMMMMMANNNOAMUMMMMUMMMMMMMMMMMMMMMMMMMMMMMUMMM
MUMMMMMMMMMMMMMMMMMMMMMMMMMMMMUMMMMMMMMMMMMMMMMMUMMMMMMMMMGAAAAAAAAMMMMMANNOAMMUMMMMUMMMMMMMMMMMMUMMMMUMMMMMMMMM
MUMMMMMMMMMMUMMMMMMUMMMMMMMMMMMMMMMMMMMMMMMMMMMMUMMMMMMMMAAEEEEEEEEAAMMMANNOAMMMMMMMMMMMMMMMMMMMMUMMMMUMMMMMMMMM
MMMMMMMMMMMMUMMMMMMUMMMMMMMMMMUMMMMMMUMMMMMMMMMMMMMMMMMMAEEFFFFFFFFEEAMANNOAMMMMMMMMUMMMMMMMMMMMMMMMMMMMMMMMMMMM
MUMMMMUMMMMMMMMMMMMMMMMMMMMMMMUMMMMMMUMMMMMMMMMMAAAAAAMUAEFFFFFFFFFFGAMANOAMMMMMMMMMUMMMMMMMMMMMMMMMMMUMMMMMMMMM
MUMMMMUMMMMMMMMMMMMUMMMMUMMMMMMMMMMMMMMMMMMMMMAAEEEEEEAAMAEGGFFFFGGGAMMANAMMMMMMMMMMMMMMMMMMMMMMMMMMMMUMMMMMMMMM
MMMMMMMMMMMMMMMMMMMUMMMMUMMMMMMMMMMMMUMMMMUMMAEEFFFFFFEEAGAAAEGGGAAAMMMANAMMMMMMMMMMUMMMMMMUMMMMMMMMMMMMMMMMMMMM
MMMMMMUMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMUMMMMUMMAEFFFFFFFFGAGMMUAAAAMMMMMANAMMMMMMMMMMMUMMMMMMUMMMMMMMMMMUMMMMMMUMM
MMMMMMUMMMMMMMMMMMMMMMMMUMMMMMMMMMMMMMMMMMMMMMAEGGGGGGGAMGMMUMMMMMMMMMMAMUMMMMUMMMMMMMMMMMMMMMMMMMMMMMUMMMMMMUMM
MMMMMMMMMMMMMMMMMMMMMMMMUMMMMMMMMMMMMMMMMMUMMMMAAAAAAAAMGGMMMMMMMMMMMMMMMUMMMMUMMMMMMMMMMMMUMMMMUMMMMMMMMMMMMMMM
MMMMMMUMMMMMMUMMMMMMMMMMMMMMMMMMMMMMMMMMMMUMMMAAAAAAAAAAGAAAAAAAAAMMMMMMMMMMMMMMMMMMMMMMMMMUMMMMUMMMMMMMMMMMMUMM
MMMMMMUMMMMMMUMMMMMMMMMMUMMMMMMUMMMMMMMMMMMMMAQQQQQQQQQQGQQQQQQQQQAMMMMMMMMMMMUMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMUMM
UMMMMMMMMMMMMMMMMMMMMMMMUMMMMMMUMMMMMMMMMMUMMAQRRRRRRRRRGRRRRRRRRJAMMMMMMMMMMMUMMMMMMMMMMMMMMMMMUMMMMMMMMMMMMMMM
UMMMMMMMMMMMMUMMMMUMMMMMMMMMMMMMMMMMMMMMMMUMMAQRRRRRRRRRRRRRRRRRRJAUMMMMMMMMMMMMMMMMMMMMMMMMMMMMUMMMMMMMMMMMMMMM
MMMMMMMMMMMMMUMMMMUMMMMMMMMMMMMUMMMMUMMMMMMMMAQRRRRRRRRRRRRRRRRRRJAUMMMMMMMMMMUMMMMMMUMMMMMMMMMMMMMMMMMMMMMMMMMM
UMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMUMMMMUMMMMMMMMAQRRRRRRRRRRRRRRRRRRJAMMMMMMMMMMMUMMMMMMUMMMMMMMMMMUMMMMMMUMMMMMMMM
UAAAAAAAAAAAAAAAAAUAAAAAAAAAAAAAAAAAAAAAAAAAAAAQRRRRRRRRRRRRRRRRJAAUAAAAUAAAAAAAAAAAAAAAAAAAAAAAUAAAAAAUAAAAAAAA
LLLLLLLLLLLLLLLLLLULLLLLLLLLLLLLLLLLULLLLLLLLLAQRRRRRRRRRRRRRRRRJALULLLLULLLLLLLLLLLLULLLLULLLLLLLLLLLLLLLLLLLLL
LMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMUMMMMMMMMMAQRRRRRRRRRRRRRRRRJAMMMMMMMMMMMMMMMMMMMUMMMMUMMMMMMMMMMMMMMMMMMMMX
LMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMAQRRRRRRRRRRRRRRRRJAMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMX
LMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMAQRRRRRRRRRRRRRRRRJAMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMX
LMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMAQRRRRRRRRRRRRRRRRJAMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMX
LMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMAQRRRRRRRRRRRRRRRRJAMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMX
LMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMAQRRRRRRRRRRRRRRJAMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMX
LMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMAQRRRRRRRRRRRRRRJAMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMX
LMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMAQRRRRRRRRRRRRRRJAMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMX
LMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMAQJJJJJJJJJJJJJJJAMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMX
LMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMAAAAAAAAAAAAAAAAMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMX
LMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMX
LMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMX
LMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMX
LMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMX
LXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
```

#### pic_curse_table (48 x 28)

Legend: the picture palette (2.3).

```
XMXMXMXMXMXMXMXMXMXMXAAAAAAAAMXMXMXMXMXMXMXMXMXM
MXMXMXMXMXMXMXMXMXMAAKKKKKKKKAAXMXMXMXMXMXMXMXMX
XMXMXMXMXMXMXMXMXMAKKLLLLLLLLKKAXMXMXMXMXMXMXMXM
MXMXMXMXMXMXMXMAAAKLLLLLLLLLLLLKAXMXMXMXMXMXMXMX
XMXMXMXMXMXMXAAKKKLLLLLLLLLLLLLLKAAMXMXMXMXMXMXM
MXMXMXMXMXMAAKKLLLLLLLLLLLLLLLLLLKKAAXMXMXMXMXMX
XMXMXMXMXMAKKLLLLLLLALLLLLLLALLLLLLKKAXMXMXMXMXM
MXMXMXMXMXAKLLLLLLLLLALLLLLALLLLLLLLLKAXMXMXMXMX
XMXMXMXMXMAKLLLLLLLLLLLLLLLLLLLLLLLLLMAMXMXMXMXM
MXMXMXMXMXMAKLLLLLLLLLLLLLLLLLLLLLLLLMAXMXMXMXMX
XMXMXMXMXMXMAKMMMMMMMMMMMMMMMMLLAAMMMAXMXMXMXMXM
MXMXMXMXMXMXMAAAAAAAAAAAAAAAAAKANNAAAXMXMXMXMXMX
UMXMXMXMXMXUXMXMXMXMUMXMXMXMXMANNOAMXMXMXMXMXUXM
MXMXMXUXMXMXMXMUMXMXMXMXMXMXMXANOAAXMXMXUXMXMXMX
MUMMMMMMMMUMMMMMMMMMMMMMMMMMMANONNNAMMMMMMMMMMUM
MMMMMUMMMMMMMMMMMMMMMMMMMAAAAMAANOAMMMMMMUMMMMMM
UMMMMMMMMMMMMMMMMMMMAAAAAEEEEAMANAMMUMMMMMMMMUMM
MMMMMMMMMMMMMMMMMMMAEEEEAEGGGAANAMMMMMMMUMMMMMMM
MMMMMMMMMMMMMMMUMMMAEGGGAAAAAMMAMMMUMMMMMMMMMMMM
MMMMMMMMMMUMMMMMMMMMAAAAGAAAMMUMMMMMMMMMMMMMMMMM
AAAAAUAAAAAAAAAAUAAAQQQQGQQQAAAAAAAAAAAAAAAAAAAA
LLLLLLLLLLLLLLLLLLLAQRRRRRRJALLLLLLLLLLLLLLLLLLL
LMMMMMMMMMMMMMMMMMMAQRRRRRRJAMMMMMMMMMMMMMMMMMMX
LMMMMMMMMMMMMMMMMMMAQRRRRRRJAMMMMMMMMMMMMMMMMMMX
LMMMMMMMMMMMMMMMMMMAQRRRRRRJAMMMMMMMMMMMMMMMMMMX
LMMMMMMMMMMMMMMMMMMMAQJJJJJAMMMMMMMMMMMMMMMMMMMX
LMMMMMMMMMMMMMMMMMMMMAAAAAAMMMMMMMMMMMMMMMMMMMMX
LXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
```

#### pic_cellar_zoom (112 x 72)

Legend: the picture palette (2.3).

```
XJXJXJXJXJXJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJXJXJXJXJXJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJAAAAAAAAAAAJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJAAACCCCCCCCCCCAAAJJJJXJJJJJJJJJJJXXJXJXJXJXJXXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXXJX
XJJJJJJJJJJJXAACCCCCCCCCCCCCCCCCAAJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJAACCCCCCCCCCCCCCCCCCCCCAAXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJACCCCCCCCCCCCCCCCCCCCCCCCCAJXJXJXJXJXJXJJJJJJJJJJJXJJJJJJJJJJJXJJAAAAAJJJJXJJJJJJJJJJJXJXJXJXJXJXJXJJJ
XJJJJJJJJACCCCCCCCCCCCCCCCCCCCCCCCCCCAJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJAAAHHHHHAAJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJACCCCCCCCCCCCCCCCCCCCCCCCCCCCCAJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJAHHHIIIIIHHAAXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAJJJJJJJJXJJJJJJJJJJJXJJJJJJJJAAHIIIIIIIIIIHHAXJXJXJXJXJXXJJJJJJJJJJJXJJJ
XJJJJJJACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCDAJJJJJJJJXJJJJJJJJJJJXJJJJJJJAHHIIIIIIIIIIIIIJAJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAJJJJJJJXJJJJJJJJJJJXJJJJJJAHIIIIIIIIIIIIIIIJHAJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCDAJJJJJJJXJJJJJJJJJJJXJJJJJJAHIIIIIIIIIIIIIIIJIHAJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCDAJJJJJJJXJJJJJJJJJJJXJJJJJAHIIIIIIIIIIIIIIIIJIJAJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCDAJJJJJJJXJJJJJJJJJJJXJJJJJAHIIIIIIIIIIIIIIIIJIIHAJJJJJJJXJJJJJJJJJJJXJJJ
XXJXJACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCDAJJJJJJJXJJJJJJJJJJJXXJXJAMMMMMMMMMMMMMMMMMMJMMMAJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCDAJJJJJJJXJJJJJJJJJJJXJJJJAHIIIIIIIIIIIIIIIIIJIIIJAJJJJJJXJJJJJJJJJJJXJJJ
XJJJJACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCDAJJJJJJJXJJJJJJJJJJJXJJJAHIIIIIIIIIIIIIIIIIIJIIIJAJJJJJJXJJJJJJJJJJJXJJJ
XJJJJACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCDAJJJJJJJXJXJXJXJXJXJXJJJAHIIIIIIIIIIIIIIIIIIJIIIJAJJJJJJXJJJJJJJJJJJXJXJ
XJJJJACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCDAJJJJJJJXJJJJJJJJJJJXJJJAHIIIIIIIIIIIIIIIIIIJIIIJAJJJJJJXJJJJJJJJJJJXJJJ
XJJJJACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCDAJJJJJJJXJJJJJJJJJJJXJJJAHIIIIIIIIIIIIIIIIIIJIIIJHAJJJJJXJJJJJJJJJJJXJJJ
XJJJJACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCDAXJXJXJXXJJJJJJJJJJJXJJJAHIIIIIIIIIIIIIIIIIIJIIIJJAJJJJJXXJXJXJXJXJXXJJJ
XJJJJACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCDAJJJJJJJXJJJJJJJJJJJXJJJAHIIIIIIIIIIIIIIIIIIJIIIJJAJJJJJXJJJJJJJJJJJXJJJ
XJJJJACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCDAJJJJJJJXJJJJJJJJJJJXJJJAHIIIIIIIIIIIIIIIIIIJIIIJAJJJJJJXJJJJJJJJJJJXJJJ
XJJJJACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCDAJJJJJJJXJJJJJJJJJJJXJJJAHIIIIIIIIIIIIIIIIIIJIIIJAXJXJXJXJJJJJJJJJJJXJJJ
XJJJJACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCDAJJJJJJJXJJJJJJJJJJJXJJJAHIIIIIIIIIIIIIIIIIIJIIIJAJJJJJJXJJJJJJJJJJJXJJJ
XJJJJACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCDAJJJJJJJXJJJJJJJJJJJXJJJJAHIIIIIIIIIIIIIIIIIJIIIJAJJJJJJXJJJJJJJJJJJXJJJ
XJJJJACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCDAJJJJJJJXJJJJJJJJJJJXJJJJAHIIIIIIIIIIIIIIIIIJIIIJAJJJJJJXJJJJJJJJJJJXJJJ
XJJJJACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCDAJJJJJJJXJJJJJJJJJJJXJJJJAMMMMMMMMMMMMMMMMMMJMMMAJJJJJJJXJJJJJJJJJJJXJJJ
XJJJAAAAAACCCCCCCCCCCCCCCCCCCCCCCCCCCCCDAJJJJJJJXJJJJJJJJJJJAAAAAJAHIIIIIIIIIIIIIIIIJIIJAJAAAAJJXJJJJJJJJJJJXJJJ
XJXAKKKKKKACCCCCCCCCCCCCCCCCCCCCCCCCCCCDAJJJJJJJXJJJJJJJJJAAHHHHHAAAHIIIIIIIIIIIIIIIJIJAAAHHHHAAAJJJJJJJJJJJXJJJ
XJJAKLLLLMACCCCCCCCCCCCCCCCCCCCCCCCCCCCDAJJJJJJJXJJJJJJJAAHHIIIIIHHAHIIIIIIIIIIIIIIIJJAHHHIIIIHHJAJJJJJJJJJJXJJJ
XJJAKLLLLMACCCCCCCCCCCCCCCCCCCCCCCCCCCCDAJJJJJJJXJJJJJJAHHIIIIIIIIIIAHIIIIIIIIIIIIIIJAHIIIIIIIIIJHAAJJJJJJJJXJJJ
XJJAKLLLLMACCCCCCCCCCCCCCCCCCCCCCCCCCCCDAJJJJJJJXXJXJXAHIIIIIIIIIIIIJAHJIIIIIIIIIIIJAIIIIIIIIIIIJIHHAJJJJJJJXXJX
XJJAKLLLLMACCCCCCCCCCCCCCCCCCCCCCCCCCCCDAJJJJJJJXJJJJAHIIIIIIIIIIIIIJIAAHJIIIIIIJJJAIIIIIIIIIIIIJIIIJAJJJJJJXJJJ
XJJAAAAAAAAAAAAAACCCCCCCCCCCCCCCCCCCCCCDAJJJJJJJXJJJAHIIIIIIIIIIIIIIJIIJAAHJJJJJAAAIIIIIIIIIIIIIJIIIJAJJJJJJXJJJ
XJJAKKKKKKKKKKKKKACCCCCCCCCCCCCCCCCCCCCDAJXJXJXJXJJAHIIIIIIIIIIIIIIIJIIIJAAAAAAAAHIIIIIIIIIIIIIIJIIIJHAJXJXJXJJJ
XJJAKLLLLLLLLLLLMACCCCCCCCCCCCCCCCCCCCCDAJJJJJJJXJJAHIIIIIIIIIIIIIIIJIIIJHAJJJJJAHIIIIIIIIIIIIIIJIIIJIHAJJJJXJJJ
XJJAKLLLLLLLLLLLMACCCCCCCCCCCCCCCCCCCCCDAJJJJJJJXJAHIIIIIIIIIIIIIIIIJIIIJJAJJJJAHIIIIIIIIIIIIIIIJIIIJIJAJJJJXJJJ
XJJAKLLLLLLLLLLLMACCCCCCCCCCCCCCCCCCCCCDAJJJJJJJXJAMMMMMMMMMMMMMMMMMJMMMJMMAJJJAMMMMMMMMMMMMMMMMJMMMJMMMAJJJXJJJ
XJJAKLLLLLLLLLLLMACCCCCCCCCCCCCCCCCCCCCDAJJJJJJJXAHIIIIIIIIIIIIIIIIIJIIIJIJAJJJAHIIIIIIIIIIIIIIIJIIIJIIJAJJJXJJJ
XJJAAAAAAAAAAAAAAAAAAAACCCCCCCCCCCCCCCCDAJJJJNJJXAHIIIIIIIIIIIIIIIIIJIIIJIJAJJAHIIIIIIIIIIIIIIIIJIIIJIIJAJJJXJJJ
XJJAKKKKKKKKKKKKKKKKKKKACCCCCCCCCCCCCCCDAJJJJOJJXAHIIIIIIIIIIIIIIIIIJIIIJIIHAJAHIIIIIIIIIIIIIIIIJIIIJIIIJAJJXJJJ
XJJAKLLLLLLLLLLLLLLLLLMACCCCCCCCCCCCCCCDAJJJAAAJXAHIIIIIIIIIIIIIIIIIJIIIJIIJAJAHIIIIIIIIIIIIIIIIJIIIJIIIJAJJXJJJ
XJJAKLLLLLLLLLLLLLLLLLMACCCCCCCCCCCCCCCDAJJABBBAAHIIIIIIIIIIIIIIIIIIJIIIJIIJAJAHIIIIIIIIIIIIIIIIJIIIJIIIJAJJXJJJ
XXJAKLLLLLLLLLLLLLLLLLMACCCCCCCCCCCCCCCDAJJABBKAAHIIIIIIIIIIIIIIIIIIJIIIJIIJAAHIIIIIIIIIIIIIIIIIJIIIJIIIJAJJXJJJ
XJJAKLLLLLLLLLLLLLLLLLMACCCCCCCCCCCCCCCDAJJABBKAAHIIIIIIIIIIIIIIIIIIJIIIJIIJAAHIIIIIIIIIIIIIIIIIJIIIJIIIJAJJXJJJ
XJJAAAAAAAAAAAAAAAAAAAAAAAAAACCCCCCCCCCDAJJABBKAAHIIIIIIIIIIIIIIIIIIJIIIJIIJAAHIIIIIIIIIIIIIIIIIJIIIJIIIJAJJXJJJ
XJJAKKKKKKKKKKKKKKKKKKKKKKKKKACCCCCCCCCDAJJABBKAAHIIIIIIIIIIIIIIIIIIJIIIJIIJAAHIIIIIIIIIIIIIIIIIJIIIJIIIJAJJXJXJ
XJJAKLLLLLLLLLLLLLLLLLLLLLLLMACCCCCCCCCDAJJABBKAAHIIIIIIIIIIIIIIIIIIJIIIJIIJAAHIIIIIIIIIIIIIIIIIJIIIJIIIJAJJXJJJ
XJJAKLLLLLLLLLLLLLLLLLLLLLLLMACCCCCCCCCDAJJABBKAAHIIIIIIIIIIIIIIIIIIJIIIJIIJAJAHIIIIIIIIIIIIIIIIJIIIJIIIJAJJXJJJ
XJJAKLLLLLLLLLLLLLLLLLLLLLLLMACCCCCCCCCDAXJABKKAXAHIIIIIIIIIIIIIIIIIJIIIJIIJAJAHIIIIIIIIIIIIIIIIJIIIJIIIJAJXXJJJ
XJJAKLLLLLLLLLLLLLLLLLLLLLLLMACCCCCCCCCDAJJJAAAJXAHIIIIIIIIIIIIIIIIIJIIIJIIJAJAHIIIIIIIIIIIIIIIIJIIIJIIIJAJJXJJJ
XJJAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACCCDAJJJJJJJXAHIIIIIIIIIIIIIIIIIJIIIJIJAJJAHIIIIIIIIIIIIIIIIJIIIJIIJAJJJXJJJ
XJJAKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKACCDAJJJJJJJXAHIIIIIIIIIIIIIIIIIJIIIJIJAJJJAHIIIIIIIIIIIIIIIJIIIJIIJAJJJXJJJ
XJJAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMACCDAJJJJJJJXJAMMMMMMMMMMMMMMMMMJMMMJMMAJJJAMMMMMMMMMMMMMMMMJMMMJMMMAJJJXJJJ
XJJAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMACCDAJJJJJJJXJAHIIIIIIIIIIIIIIIIJIIIJJAJJJJAHIIIIIIIIIIIIIIIJIIIJIJAJJJJXJJJ
XJJAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMACCDAJJJJJJJXJJAHIIIIIIIIIIIIIIIJIIIJJAXJXJXAHIIIIIIIIIIIIIIJIIIJIJAAAAAAJJJ
XJJAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMACCDAJJJJJJJXJJAHIIIIIIIIIIIIIIIJIIIJAJJJJJJAHIIIIIIIIIIIIIIJIIIJJAAKKKKKAJJ
XJJAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAJJJJJJXJJJAHIIIIIIIIIIIIIIJIIJAJJJJJJJJAHIIIIIIIIIIIIIJIIIJJAALLLLLKAJ
XJXAKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKAJJJJJXJJJJAHIIIIIIIIIIIIIJIIJAJJJJJJJJJAHIIIIIIIIIIIIJIIIJAKLLLLLLMAJ
MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMAHIIIIIIIIIIIIJJJAMMMMMMMMMMMAHIIIIIIIIIIIJIIJAMAKLLLLLMAM
MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMAHJIIIIIIIIIIJAAMMMMMMMMMMMMMAHJIIIIIIIIIJJJAMMMAKMMMMAMX
MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMAAHJIIIIIJJJAMMMMMMMMMMMMMMMMAAHJIIIIIJJJAAMMMMMAAAAAMMX
MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMAAHJJJJAAAMMMMMMMMMMMMMMMMMMMAAHJJJJAAAMMMMMMMMMMMMMMX
MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMAAAAAMMMMMMMMMMMMMMMMMMMMMMMMAAAAAMMMMMMMMMMMMMMMMMX
MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMX
MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMX
MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMX
MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMX
MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMX
MXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
```

#### pic_cellar_table (48 x 28)

Legend: the picture palette (2.3).

```
XJJJJJJAAAAAAJJJXJJJJJJJXJJJJJJJXJJJJJJJXJJJJJJJ
XJJJJAACCCCCCAAJXJJJJJJJXJJJJJJJXJJJJJJJXJJJJJJJ
XJJJACCCCCCCCCCAXJJJJJJJXJJJJJJAAAAAJJJJXJJJJJJJ
XJJACCCCCCCCCCCCAJJJJJJJXJJJJAAHHHHHAJJJXJJJJJJJ
XJACCCCCCCCCCCCCCAJJJJJJXJJJAHHIIIIIHAJJXJJJJJJJ
XACCCCCCCCCCCCCCDAJJJJJJXJJJAMMMMMMMMMAJXJJJJJJJ
XACCCCCCCCCCCCCCDAJJJJJJXJJAHIIIIIIIIJAJXJJJJJJJ
XACCCCCCCCCCCCCCDAJJJJJJXJJAHIIIIIIIIJAJXJJJJJJJ
XACCCCCCCCCCCCCCDAJJJJJJXJJAHIIIIIIIIJAJXJJJJJJJ
XACCCCCCCCCCCCCCDAJJJJJJXJJAHIIIIIIIIJAJXJJJJJJJ
XAAAAACCCCCCCCCCDAJJJJJJXJJAMMMMMMMMMMAJXJJJJJJJ
AKKKKKACCCCCCCCCDAJJJJJJAAAAAHIIIIIIIJAAAAJJJJJJ
AKLLLMACCCCCCCCCDAJJJJJAHHHHHAHIIIIJJAHHHHAJJJJJ
AKLLLMACCCCCCCCCDAJJJJAHIIIIIIAHJJJAAIIIIIHAJJJJ
AAAAAAAAAACCCCCCDAJJJAHIIIIIIIIAAAAHIIIIIIIHAJJJ
AKKKKKKKKKACCCCCDAJJJAMMMMMMMMMMAAMMMMMMMMMMMAJJ
AKLLLLLLLMACCCCCDAJJAHIIIIIIIIIJAAHIIIIIIIIIJAJJ
AAAAAAAAAAAAAACCDAJJAHIIIIIIIIIIHAHIIIIIIIIIJAJJ
AKKKKKKKKKKKKKACDAJJAHIIIIIIIIIIJAHIIIIIIIIIJAJJ
AKLLLLLLLLLLLMACDAJJAHIIIIIIIIIIJAHIIIIIIIIIJAJJ
AKLLLLLLLLLLLMACDAJJAHIIIIIIIIIJAAHIIIIIIIIIJAJJ
AAAAAAAAAAAAAAAAAAJJJAMMMMMMMMMMAAMMMMMMMMMMMAJJ
AKKKKKKKKKKKKKKKKKAJJAHIIIIIIIJAXJAHIIIIIIIJAJJJ
AKLLLLLLLLLLLLLLLMAJJJAHIIIIIJJAXJJAHIIIIIJAJJJJ
MMMMMMMMMMMMMMMMMMMMMMMAHJJJJAAMMMMMAHJJJJAMMMMM
MMMMMMMMMMMMMMMMMMMMMMMMAAAAAMMMMMMMMAAAAAMMMMMX
MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMX
MXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
```

#### pic_moat_zoom (112 x 72)

Legend: the picture palette (2.3).

```
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAKKKACAKKKACAKKKACAKKKACAKKKACAKKKACCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAKLMAAAKLMAAAKLMAAAKLMAAAKLMAAAKLMACCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAKLMAKAKLMAKAKLMAKAKLMAKAKLMAKAKLMAACCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAKMMALAKMMALAKMMALAKMMALAKMMALAKMMAACCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAAAALLLAAALLLAAALLLAAALLLAAALLLAAAMACCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMACCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMACCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMACCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMACCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMACCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMACCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMACCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLLXXXXLLLLLLLLLLLLLLMACCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLLXXXXLLLLLLLLLLLLLLMACCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLLXXXXLLLLLLLLLLLLLLMACCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLLXXXXLLLLLLLLLLLLLLMACCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLLXXXXLLLLLLLLLLLLLLMACCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLLXXXXLLLLLLLLLLLLLLMACCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLLXXXXLLLLLLLLLLLLLLMACCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLLXXXXLLLLLLLLLLLLLLMACCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMACCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMACCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMACCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMACCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMACCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMACCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMACCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMACCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMACCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAAAAACCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMACCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAALLLLLAACCCCCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMACCCCCCCCCCCCCCC
DCDCDCDCDCDCDCDCDCDCDCDCDCDCDCDCALLMMMMMLLACDCDCDCDCDCDCDCDCDAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMACDCDCDCDCDCDCDC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCALMMMMMMMXACCCCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMACCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCALMMMMMMMXACCCCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMACCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCALMMMMMMMXAACCCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMACCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAALXXXXXXABBACCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMACCCCCCCCCCCCCCC
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABBAAAAAAABBKAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
EEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEABBBBBBBBBBBKAEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEE
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFABBBBBBBBBNNKAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFABBBBBBBBNONNNNNFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFABBBBBBBBNPPFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFAAAAAAAAAAABBBBBBBKAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFAAABBBBBBBBBBBABKKKKKAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFABBBBBBBBBBBBBBBAAAAAAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
UUUUUUUUUUUUUUUUUAABBBBBBBBBBBBBBBBBBBBBAUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUU
UVVVVVVVVVVVVVVVABBBBBBBBBBBBBBBBBBBBBBBBAVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVW
UVVVVVVVVVVVVVVABBBBBKKKKKKKKBBBBBBBBBBBBBAVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVW
UVVVVVVVVVVVVVVABBBBBBBBBBBBBBBBBBBBBBBBBKAVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVW
UUUVVVVVVVVVUUUABBBBBBBBBBBBBBBBBBBBBBBBBBBAVVVVVVVUUUUVVVVVVVVVUUUUVVVVVVVVVUUUUVVVVVVVVVUUUUVVVVVVVVVUUUUVVVVW
UVVVVVVVVVVVVVVABBBBBBBBBBBBBBBBBBBBBBBBBBKAVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVW
UVVVVVVVVVVVVVVABBBBBBBBBBBBBBBBBBBBBBBBBKAVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVW
UVVVVVVVVVVVVVVVABBBBBBBBBBBBBBBBBBBBBBBBKAVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVW
UUUUVVVVVVVVVUUUABKBBBBBBBBBBBBBBBBBBBBBKAUVVVVVVVVVUUUUVVVVVVVVVUUUUVVVVVVVVVUUUUVVVVVVVVVUUUUVVVVVVVVVUUUUVVVW
UVVVVVVVVVVVVVVVVAABKBBBBBBBBBBBBBBBBBKKAVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVW
UVVVVVVVVVVVVVVVVVVAABKBBBBBBBBBBBBKKKAAVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVW
UVVVVVVVVVVVVVVVVVVVVAABKKKKKKKKKKKAAAVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVW
UUUUUVVVVVVVVVUUUUVVVVVAAAAAAAAAAAAVVVVVUUUUVVVVVVVVVUUUUVVVVVVVVVUUUUVVVVVVVVVUUUUVVVVVVVVVUUUUVVVVVVVVVUUUUVVW
UVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVW
UVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVW
UVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVW
UVUUUUVVVVVVVVVUUUUVVVVVVVVVUUUUVVVVVVVVVUUUUVVVVVVVVVUUUUVVVVVVVVVUUUUVVVVVVVVVUUUUVVVVVVVVVUUUUVVVVVVVVVUUUUVW
UVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVW
UVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVW
UVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVW
UVVUUUUVVVVVVVVVUUUUVVVVVVVVVUUUUVVVVVVVVVUUUUVVVVVVVVVUUUUVVVVVVVVVUUUUVVVVVVVVVUUUUVVVVVVVVVUUUUVVVVVVVVVUUUUW
UVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVW
UVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVW
UVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVW
UVVVUUUUVVVVVVVVVUUUUVVVVVVVVVUUUUVVVVVVVVVUUUUVVVVVVVVVUUUUVVVVVVVVVUUUUVVVVVVVVVUUUUVVVVVVVVVUUUUVVVVVVVVVUUUU
UVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVW
UVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVW
UWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW
```

#### pic_moat_table (48 x 28)

Legend: the picture palette (2.3).

```
CCCCCCCCCCCCCCCCCCCCCCCCCAKKAKKAKKAKKAKKACCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCAAAKAAKAAKAAKAAKACCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLMACCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLMACCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLMACCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLMACCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLMACCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLMACCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLMACCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLMACCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLMACCCCCC
DCDCDCDCDCDCDCDAACDCDCDCDAKLLLLLLLLLLLLLMADCDCDC
CCCCCCCCCCCCCCABBACCCCCCCAKLLLLLLLLLLLLLMACCCCCC
AAAAAAAAAAAAAABBBBAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
EEEEEEEEEEEEEABBABBAEEEEEEEEEEEEEEEEEEEEEEEEEEEE
EFFFFFFFFFAAAABBBKNNFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFAABBBBABKAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
UUUUUUUABBBBBBBAAAUUUUUUUUUUUUUUUUUUUUUUUUUUUUUU
UVVVVVABBBBBBBBBBBAVVVVVVVVVVVVVVVVVVVVVVVVVVVVW
UVVVVVABBBBBBBBBBKAVVVVVUUUVVVVVVUUUVVVVVVUUUVVW
UVVVVVVABKBBBBBKKAVVVVVVVVVVVVVVVVVVVVVVVVVVVVVW
UVVVVVVVAABKKKKAAVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVW
UVVVVVUUUVAAAAAUUUVVVVVVUUUVVVVVVUUUVVVVVVUUUVVW
UVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVW
UVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVW
UVVVVVUUUVVVVVVUUUVVVVVVUUUVVVVVVUUUVVVVVVUUUVVW
UVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVW
UWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWW
```

#### pic_village_zoom (112 x 72)

Legend: the picture palette (2.3).

```
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAQQACCAAAACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAQSQAAKKKKACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAQSSTAAKLLMACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAQSSSSQAKLLMACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAQSSSSTAKLLMACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAQSSSSSSQALLMACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAQSSSSSSSQALMACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAQSSSSSSSSTALMACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAQSSSSSSSSSSQAMACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAQSSSSSSSSSSSQAACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAQSSSSSSSSSSSSTAACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAQSSSSSSSSSSSSSQACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCAACCCCCCCCCCCCCCCCCCCCAQSSSSSSSSSSSSSSTACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCAQQACCCCCCCCCCCCCCCCCCAQSSSSSSSSSSSSSSSSQACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCAQSSQACCCCCCCCCCCCCCCCCAQSSSSSSSSSSSSSSSSSQACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCACCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCAQSSSTACCCCCCCCCCCCCCCCAQSSSSSSSSSSSSSSSSSSTACCCCCCCCCCACCCCCCCCCCCCCCCCCCCCANACCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCAQSSSSQACCCCCCCCCCCCCCAQSSSSSSSSSSSSSSSSSSSSQACCCCCCCCANACCCCCCCCCCCCCCCCCCANONACCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCAQSSSSSSQACCCCCCCCCCCCCAQSSSSSSSSSSSSSSSSSSSSSQACCCCCCANONACCCCCCCCCCCCCCCCCANOONACCCCCCCCCCCCCCCCC
CCCCCCCCCCCCAQSSSSSSSSQACCCCCCCCCCCAQSSSSSSSSSSSSSSSSSSSSSSTACCCCCANOOONACCCCCCCCCCCCCCCANOOOONACCCCCCCCCCCCCCCC
CCCCCCCCCCCCAQSSSSSSSSTACCCCCCCCCCCAQSSSSSSSSSSSSSSSSSSSSSSSQACCCANOOOOONACCCCCCCCCCCCCANOOOOOONACCCCCCCCCCCCCCC
CCCCCCCCCCCAQSSSSSSSSSSQACCCCCCCCCAQSSSSSSSSSSSSSSSSSSSSSSSSTACCANOOOOOOONACCCCCCCCCCCANOOOOOOOPACCCCCCCCCCCCCCC
CCCCCCCCCCAQSSSSSSSSSSSSQACCCCCCCAQSSSSSSSSSSSSSSSSSSSSSSSSSSQAANOOOOOOOOONACCCCCCCCCCANOOOOOOOONACCCCCCCCCCCCCC
CCCCCCCCCAQSSSSSSSSSSSSSSQACCCCCCAQSSSSSSSSSSSSSSSSSSSSSSSSSSANNOOOOOOOOOOONAACCCCCCCANOOOOOOOOOONACCCCCCCCCCCCC
CCCCCCCCCAQSSSSSSSSSSSSSSTADDDCCAQTTTTTTTTTTTTTTTTTTTTTTTTTTANOOOOOOOOOOOOOONNADDDDDANOOOOOOOOOOOONACCCCCCCCCCCC
CCCCCCCCAQSSSSSSSSSSSSSSSSQAFFDDDAAAAAAAAAAAAAAAAAAAAAAAAAAANOOOOOOOOOOOOOOOOONAFFFANOOOOOOOOOOOOOPACCCCCCCCCCCC
CCCCCCDAQSSSSSSSSSSSSSSSSSSQAFFFFFABBBBBBBBBBBBBBBBBBBBBBBANPPPPPPPPPPPPPPPPPPPNAFANOOOOOOOOOOOOOOONACCCCCCCCCCC
CCCDDDAQSSSSSSSSSSSSSSSSSSSTAFFFFFABBBBBBBBBBBBBBBBBBBBBBBBAAAAAAAAAAAAAAAAAAAAAFFANOOOOOOOOOOOOOOOONACCCCCCCCCC
CDDFFFAQSSSSSSSSSSSSSSSSSSSSQAFFFFABBBBBBBBBBBBBBBBBBBBBBBBKAHJAFFFFFFFFFFAHJAFFFANOOOOOOOOOOOOOOOOOONADCCCCCCCC
DFFFFAQSSSSSSSSSSSSSSSSSSSSSSQAFFFABBBBBBBBBBBBBBBBBBBBBBBBKAHJAFFFFFAFFFFAHJAFFANOOOOOOOOOOOOOOOOOOOONADDCCCCCC
DFFFAQSSSSSSSSSSSSSSSSSSSSSSSSQAFFABBBBBBBBBBBBBBBBBBBBBBBBKAHJAFFFFFAFFFFAHJAFANOOOOOOOOOOOOOOOOOOOOOPAFFDCCCCC
DFFAQTTTTTTTTTTTTTTTTTTTTTTTTTTAFFABBBBOOOBBBBBBBBBBBBBBBBBKAHJAFFFFFAFFFFAHJAFANOOOOOOOOOOOOOOOOOOOOOONAFFDDCCC
DFFFAAAAAAAAAAAAAAAAAAAAAAAAAAAFFFABBBBOOOBBBBBBBBBBBBBBBBBKAHJAFFFFFAFFFFAHJAANPPPPPPPPPPPPPPPPPPPPPPPPNAFFFDCC
DFFFFABBBBBBBBBBBBBBBBBBBBBBKAFFFFABBBBOOOBBBBBBBBBBBBBBBBBKAHJAFFFFFAFFFFAHJAFAAAAAAAAAAAAAAAAAAAAAAAAAAFFFFFDC
DFFFFABBBBBBBBBBBBBBBBBBBBBBKAFFFFABBBBBBBBBBBBBBBBBBBBBBBBKAHJAFFFFFAFFFFAHJAFABBBBBBBBBBBBBBBBBBBBBBKAFFFFFFGC
DFFFFABBBBBBBBBBBBBBBBBBBBBBKAFFFFABBBBBBBBBBBBBBBBBBBBBBBBKAHJAFFFFFAFFFFAHJAFABBBBBBBBBBBBBBBBBBBBBBKAFFFFFFFD
DFFFFABBBBBBBBBBBBBBBBBBBBBBKAFFFFABBBBBBBBBBBBBBBBBBBBBBBBKAHJAFFFFFAFFFFAHJAFABBBBBBBBBBBBBBBBBBBBBBKAFFFFFFFG
DFFFFABBBBOOOBBBBBBBBBBBBBBBKAFFFFABBBBBBBBBBBBBBBBBBBBBBBBKAHJAFFFFFAFFFFAHJAFABBBBBBBBBBBBBBBBBBBBBBKAFFFFFFFG
DFFFFABBBBOOOBBBBBBBBBBBBBBBKAFFFFABBBBBBBBBBBBBBBBBBBBBBBBKAHJAFFFFFAFFFFAHJAFABBBBOOOBBBBBBBBBBBBBBBKAFFFFFFFG
DFFFFABBBBOOOBBBBBBBBBBBBBBBKAFFFFABBBBBBBBBBJJJJJBBBBBBBBBKAHJAFFFAAAAFFFAHJAFABBBBOOOBBBBBBBBBBBBBBBKAFFFFFFFG
DFFFFABBBBBBBBBBBBBBBBBBBBBBKAFFFFABBBBBBBBBBJJJJJBBBBBBBBBKAHJAFFAHHHHAFFAHJAFABBBBOOOBBBBBBBBBBBBBBBKAFFFFFFFG
DFFFFABBBBBBBBBBBBBBBBBBBBBBKAFFFFABBBBBBBBBBJJJJJBBBBBBBBBKAHJAFFAHIIJAAFAHJAFABBBBBBBBBBBBBBBBBBBBBBKAFFFFFFFG
DFFFFABBBBBBBBBBBBBBBBBBBBBBKAFFFFABBBBBBBBBBJJJJJBBBBBBBBBKAHJAAAAHIIJAKAAHJAFABBBBBBBBBBBBBBBBBBBBBBKAFFFFFFFG
DFFFFABBBBBBBBBJJJJJBBBBBBBBKAFFFFABBBBBBBBBBJJJJJBBBBBBBBBKAHJAKKAHJJJAXKKAJAFABBBBBBBBBJJJJJBBBBBBBBKAFFFFFFFG
DFFFFABBBBBBBBBJJJJJBBBBBBBBKAFFFFABBBBBBBBBBJJJJJBBBBBBBBBKAHAKXXXAAAAXXXXKAAFABBBBBBBBBJJJJJBBBBBBBBKAFFFFFFFG
DFFFFABBBBBBBBBJJJJJBBBBBBBBKAFFFFABBBBBBBBBBJJJJJBBBBBBBBBKAAKXXXXXXXXXXXXXKAFABBBBBBBBBJJJJJBBBBBBBBKAFFFFFFFG
DFFFFABBBBBBBBBJJJJJBBBBBBBBKAFFFFABBBBBBBBBBJJJJJBBBBBBBBBKAKLXXXXXXXXXXXXXMAFABBBBBBBBBJJJJJBBBBBBBBKAFFFFFFFG
DFFFFABBBBBBBBBJJJJJBBBBBBBBKAFFFFABBBBBBBBBBJJJJJBBBBBBBBBKAKLLXXXXXXXXXXXLLKAABBBBBBBBBJJJJJBBBBBBBBKAFFFFFFFG
DFFFFABBBBBBBBBJJJJJBBBBBBBBKAFFFFABBBBBBBBBBJJJJJBBBBBBBBBKAKLLLLXXXXXXXLLLLMAABBBBBBBBBJJJJJBBBBBBBBKAFFFFFFFG
DFFFFABBBBBBBBBJJJJJBBBBBBBBKAFFFFABBBBBBBBBBJJJJJBBBBBBBBBKAKLLLLLLLLLLLLLLLMAABBBBBBBBBJJJJJBBBBBBBBKAFFFFFFFG
DFFFFABBBBBBBBBJJJJJBBBBBBBBKAFFFFABBBBBBBBBBJJJJJBBBBBBBBBAKLLLLLLLLLLLLLLLLMAABBBBBBBBBJJJJJBBBBBBBBKAFFFFFFFG
DFFFFABBBBBBBBBJJJJJBBBBBBBBKAFFFFABBBBBBBBBBJJJJJBBBBBBBBBKAKLLLLLLLLLLLLLLLMAABBBBBBBBBJJJJJBBBBBBBBKAFFFFFFFG
AAAAAABBBBBBBBBJJJJJBBBBBBBBKAAAAAABBBBBBBBBBJJJJJBBBBBBBBBKAKLLLLLLLLLLLLLLLMAABBBBBBBBBJJJJJBBBBBBBBKAAAAAAAAA
EEEEEABKKKKKKKKJJJJJKKKKKKKKKAEEEEABKKKKKKKKKJJJJJKKKKKKKKKKAKLLLLLLLLLLLLLLLMAABKKKKKKKKJJJJJKKKKKKKKKAEEEEEEEE
EFFFFFAAAAAAAAAAAAAAAAAAAAAAAFFFFFFAAAAAAAAAAAAAAAAAAAAAAAAAFAKLLLLLLLLLLLLLMAFFAAAAAAAAAAAAAAAAAAAAAAAFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFAKLLLLLLLLLLLLLMAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFAKMLLLLLLLLLMMAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFAFKMLFLLLFMAAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFAAFMMMFAAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFAAAFAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFGGGFGGGFGGGFGGGFGGGFGGGFGGGFGGGFGGGFGGGFGGGFGGGFGGGFGGGFGGGFGGGFGGGFGGGFGGGFGGGFGGGFGGGFGGGFGGGFGGGFGGGFGGGFGG
```

#### pic_village_table (48 x 28)

Legend: the picture palette (2.3).

```
CCCCCCCCCCCCCCCCCCCCACCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCAQAAACCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCAQAKKACCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCAQSQAMACCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCAQSSSQAACCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCAQSSSTAACCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCAACCCCCCCAQSSSSSQACCCCCCCCCCCCCCACCCCCCCC
CCCCCCAQQACCCCCAQSSSSSSSQACCCAACCCCCCCANACCCCCCC
CCCCCAQSTACCCCCAQSSSSSSSTACCANNACCCCCANPACCCCCCC
CCCCAQSSSQACCCAQSSSSSSSSSQAANOONACCCCANONACCCCCC
CCCAQSSSSSQACCAQTTTTTTTTTAANOOOONACCANOOONACCCCC
CCCAQSSSSSSQACAAAAAAAAAAANNPPPPPPNAANOOOOONACCCC
CCAQSSSSSSSSQAABBBBBBBBBKAAAAAAAAAANOOOOOOONACCC
DAQTTTTTTTTTTAABBBBBBBBBKAHAFFFAHANPPPPPPPPPADCC
DAAAAAAAAAAAAFABBBBBBBBBKAHAFFFAHAAAAAAAAAAAAFDC
DABBBBBBBBBKAFABBBBBBBBBKAHAFFFAHABBBBBBBBBKAFFD
DABBBBBBBBBKAFABBBBJJBBBKAHAFAAAHABBBBBBBBBKAFFG
DABBBBJJBBBKAFABBBBJJBBBKAHAAKKAAABBBBBBBBBKAFFG
DABBBBJJBBBKAFABBBBJJBBBKAAXXXXXKABBBBJJBBBKAFFG
DABBBBJJBBBKAFABBBBJJBBBKAKXXXXXMABBBBJJBBBKAFFG
AABBBBJJBBBKAAABBBBJJBBBKAKLLLLLLKABBBJJBBBKAAAA
EABKKKJJKKKKAEABKKKJJKKKKAKLLLLLMABKKKJJKKKKAEEE
EFAAAAAAAAAAFFFAAAAAAAAAAFAKLLLLMAAAAAAAAAAAFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFAKMMMAFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFAAAAFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGG
```

#### pic_woodcutter_zoom (112 x 72)

Legend: the picture palette (2.3).

```
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCACCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAFACCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAFACCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAFFACCCCCCCCCCCCCCCCCC
CCCCCCCCCCAFACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAFGACCCCCCCCCCCCCCCCCC
CCCCCCCCCCAFACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAFGGACCCCCCCCCCCCCCCCCC
CCCCCCCCCAFGACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAAAACCCCAFGGACCCCCCCCCCCCCCCCCC
CCCCCCCCCAFGACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHHHHACCCAFGGFACCCCCCCCCCCCCCCCC
CCCCCCCCCAFGFACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIIJACCCAFGGGACCCCCCCCCCCACCCCC
CCCCCCCCCAFGGACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIIJACCCAFGGGACCCCCCCCCCAFACCCC
CCCCCCCCAFGGGACCCCCCCCCCCCACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIIJACCCAFGGGGACCCCCCCCCCAFACCCC
CCCCCCCCAFGGGACCCCCCCCCCCAFACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIIJACCCCAFGGGGFACCCCCCCCCAFACCCC
CCCCCCCCAFGGGACCCCCCCCCCCAFFACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIJACCCCCAFGGGGGACCCCCCCCCAFACCCC
CCCCCCCCAFGGGFACCCCCCCCCCAFGACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIIJACCCCCAFGGGGGACCCCCCCCAFGACCCC
CCCCCCCAFGGGGGACCCCCCCCCCAFGACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIIJACCCCCAFGGGGGGACCCCCCCCAFGFACCC
CCCCCCCAFGGGGGACCCCCCCCCAFGGACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIIJACCCCCCAFGGGGGGFACCCCCCCAFGGACCC
CCCCCCCAFGGGGGACCCCCCCCCAFGGFACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIIJACCCCCCAFGGGGGGGACCCCCCCAFGGACCC
CCCCCCCAFGGGGGFACCCCCCCCAFGGGACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIIJACCCCCCCAFGGGGGGGACCCCCCCAFGGACCC
CCCCCCCAFGGGGGGACCCCCCCCAFGGGACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIIJACCCCCCCAFGGGGGGGGACCCCCCAFGGGFACC
CCCCCCAFGGGGGGGACCCCCCCCAFGGGACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIIJACCCCCCCAFGGGGGGGGACCCCCCAFGGGGACC
CCCCCCAFGGGGGGGACCCCCCCAFGGGGACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIIJACCCCCCCCAFGGGGGGGGFACCCCCAFGGGGACC
CCCCCCAFGGGGGGGFACCCCCCAFGGGGFACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIIJACCCCCCCCCAFGGGGGGGGGACCCCCAFGGGGACC
CCCCCCAFGGGGGGGGACCCCCCAFGGGGGACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIIJACCCCCCCCCAFGGGGGGGGGGACCCCAFGGGGGACC
CCCCCAFGGGGGGGGGACCCCCCAFGGGGGACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIIJACCCCCCCCCAFGGGGGGGGGGACCCCAFGGGGGFAC
CCCCCAFGGGGGGGGGACCCCCAFGGGGGGACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIIJACCCCCCCCCCAFGGGGGGGGGGFACCCAFGGGGGGAC
CCCCCAFGGGGGGGGGACCCCCAFGGGGGGFACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIIJACCCCCCCCCCCAFGGGGGGGGGGGACCCAFGGGGGGAC
CCCCCAFGGGGGGGGGFACCCCAFGGGGGGGACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIIJACCCCCCCCCCCAFGGGGGGGGGGGACCCAFGGGGGGAC
CCCCAFGGGGGGGGGGGACCCCAFGGGGGGGACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIIJACCCCCCCCCCCAFGGGGGGGGGGGGACCAFGGGGGGGAC
CCCCAFGGGGGGGGGGGACCCCAFGGGGGGGACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIIJACCCCCCCCCCCCAFGGGGGGGGGGGGFACAFGGGGGGGFA
CCCCAFGGGGGGGGGGGACCCAFGGGGGGGGACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIIJACCCCCCCCCCCCCAFGGGGGGGGGGGGGACAFGGGGGGGGA
CCCCAFGGGGGGGGGGGFACCAFGGGGGGGGFACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIIJACCCCCCCCCCCCCAFGGGGGGGGGGGGGACAFGGGGGGGGA
CCCCAFGGGGGGGGGGGGACCAFGGGGGGGGGACCCCCCCCCCCCCCCCCAACCCCCCCCCCCAHIIIJACCCCCCCCCCCCCAFGGGGGGGGGGGGGGAAFGGGGGGGGGA
DCDAFGGGGGGGGGGGGGACDAFGGGGGGGGGACDCDCDCDCDCDCDCDABBAAACDCDCDCAHIIIJACDCDCDCDCDCDCDAFGGGGGGGGGGGGGGFAFGGGGGGGGGF
CCCAFGGGGGGGGGGGGGACAFGGGGGGGGGGACCCCCCCCCCCCCCCCABKBBBAACCCCCAHIIIJACCCCCCCCCCCCCCAFGGGGGGGGGGGGGGGAFGGGGGGGGGG
CCCAFGGGGGGGGGGGGGFAAFGGGGGGGGGGACCCCCCCCCCCCCCCABKKKKKBBAACCAHIIIJACCCCCCCCCCCCCCCAFGGGGGGGGGGGGGGGAFGGGGGGGGGG
CCCAFGGGGGGGGGGGGGGAAFGGGGGGGGGGFACCCCCCCCCCCCCCABKKKKKKKBBAAHIIIJACCCCCCCCCCCCCCCAFGGGGGGGGGGGGGGGGAFGGGGGGGGGG
CCAFGGGGGGGGGGGGGGGAAFGGGGGGGGGGGACCCCCCCCCCCCCCABKKKKKKKKKBBAAIJACCCCCCCCCCCCCCCCAFGGGGGGGGGGGGGGGAFGGGGGGGGGGG
CCAFGGGGGGGGGGGGGGGAAFGGGGGGGGGGGACCCCCCCCCCCCCCABKKKKKKKKKKKBBAJACCCCCCCCCCCCCCCCAFGGGGGGGGGGGGGGGAFGGGGGGGGGGG
CCAFGGGGGGGGGGGGGGGAFGGGGGGGGGGGGACCCCCCCCCCCCCABKKKKKKKKKKKKLAJACCCCCCCCCCCCCCCCCAFGGGGGGGGGGGGGGGAFGGGGGGGGGGG
CCAFGGGGGGGGGGGGGGGAFGGGGGGGGGGGGFACCCCCCCCCCAAABKKKKKKKKKKKKLAAAAACCCCCCCCCCCCCCAFGGGGGGGGGGGGGGGGAFGGGGGGGGGGG
CCAFGGGGGGGGGGGGGGGAFGGGGGGGGGGGGGACCCCCCCCAANNABKKKKKKKKKKKKLAANNNAACCCCCCCCCCCCAFGGGGGGGGGGGGGGGAFGGGGGGGGGGGG
CAFGGGGGGGGGGGGGGGGAFGGGGGGGGGGGGGACCCCCCAANNHABKKKKKKKKKKKKKLAHHHHNNAACCCCCCCCCCAFGGGGGGGGGGGGGGGAFGGGGGGGGGGGG
CCAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACCCCCCANNHHHABKKKKKKKKKKKKLAHHHHHHHNNACCCCCCCCCCAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCANHHHHABKKKKKKKKKKKKLAIIHHHHHHHACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCANHHHHABKKKKKKKKKKKKKLAIIHHHHHHHNACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCAAAACCCCCCCCCCCCCCCCCCCAANHHHABLLLLLLLLLLLLLLAIIHHHHHHHACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
AAAAAAAAAAAAAAAAHHHHAAAAAAAAAAAAAAAAAAAAANHHHHAAAAAAAAAAAAAAAIHHHHHHHHHAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
EEEEEEEEEEEEEAHHIIIIHAEEEEEEEEEEEEEEEEEAHAANHHHHHHHHHHHIIHHHHHHHHHHHHAAAEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEE
EFFFFFFFFFFFFAHIIIIIIHAFFFFFFFFFFFFFFFFAHIIAANHHHHHHHHHHHHHHHHHHHHHAAIJAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFAHIIIIIIIIHAFFFFFFFFFFFFFFFAJIIIJAAAJHHHJHHHJHHHJHHHJAAIJIJAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFAHIIIIIIIIJAFFFFFFFFFFFFFFFAJIIIJIIIJAAAJAAAJAAAJAAAJIIIJIJAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFAHIIIJIIIIJAFFFFFFFFFFFFFFFAJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIJAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFAHIIIIIIIIJAFFFFFFFFFFFFFFFAJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIJAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFAAAHIIIIIIIIJAAAFFFFFFFFFFFFFAJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIJAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFAHHIAHIIIIIIJAIHHAFFFFFFFFFFFFAJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIJAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFAHIIIAHIIIIIIJAIIJAFFFFFFFFFFFFAJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIJAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFAHIIIIAHJJJJJAIIIIHAFFFFFFFFFFFAJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIJAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFAHIIIIIAAAAAAIIIIIJAFFFFFFFFFFFAJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIJAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFAHIIIIJIIAHIIIIJIIIJAFFFFFFFFFFFAJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIJAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFAHIIIIIIIAHIIIIIIIIJAFFFFFFFFFFFAJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFAHIIIIIIIAHIIIIIIIJAFFFFFFFFFFFFAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFAHIIIIIIIAHIIIIIIIJAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFAHIIIIIIJAHIIIIIIJAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFAHJIIIJAFAHJIIIJAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFAAHJJAFFFAAHJJAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFAAAFFFFFFAAAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGG
```

#### pic_woodcutter_table (48 x 28)

Legend: the picture palette (2.3).

```
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCACCCFCCCCCCCC
CCCCFCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHACCFCCCCCCCC
CCCCFCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIHAFGCCCCCCCC
CCCCFFCCCCCFCCCCCCCCCCCCCCCCCCCCAHIJACFGFCCCCFCC
CCCCFGCCCCCFCCCCCCCCCCCCCCCCCCCCAHJACCFGGCCCCFCC
CCCFGGCCCCCFCCCCCCCCCCCCCCCCCCCAHJACCCFGGCCCCFCC
CCCFGGCCCCCFCCCCCCCCCCCCCCCCCCAHIJACCFGGGCCCCFFC
CCCFGGFCCCFGFCCCCCCCCCCCCCCCCAHIJACCCFGGGFCCFGGC
CCCFGGGCCCFGGCCCCCCCCCCCCCCCCAHJACCCCFGGGGCCFGGC
CCFGGGGCCCFGGCCCCCCCCCCCCCCCAHJACCCCCFGGGGCCFGGC
CCFGGGGCCCFGGCCCCCCCCCCCCCCAHJACCCCCFGGGGGCCFGGF
DCFGGGGFDFGGGFDCDCDCDAAADCAHIJACDCDCFGGGGGFFGGGG
CCFGGGGGCFGGGGCCCCCCABBBAAHIJACCCCCCFGGGGGGFGGGG
CFGGGGGGCFGGGGCCCCCCABKKBBAJACCCCCCCFGGGGGGFGGGG
CFGGGGGGCFGGGGCCCCAAABKKKKBAAACCCCCFGGGGGGGFGGGG
CCCCCCCCCCCCCCCCCANABKKKKLAANNACCCCCCCCCCCCCCCCC
AAAAAAAAAAAAAAAAANHABLLLLLAHHHNAAAAAAAAAAAAAAAAA
EEEEEAHHHAEEEEEEAANHAAAAAAHHHHAEEEEEEEEEEEEEEEEE
EFFFFAHIIHAFFFFFAHAAANHHHHHAAAAFFFFFFFFFFFFFFFFG
EFFFAAHJIJAFFFFFAHIIIAAAAAAIIJAFFFFFFFFFFFFFFFFG
EFFAHAHIJAHAFFFFAHIIIIIIIIIIIJAFFFFFFFFFFFFFFFFG
EFFAHIAHAIIHAFFFAHJJJJJJJJJJJJAFFFFFFFFFFFFFFFFG
EFFAHJAAIJIJAFFFFAAAAAAAAAAAAAFFFFFFFFFFFFFFFFFG
EFFAHJJAHJJAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFAAAFAAAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGG
```

#### pic_workshop_zoom (112 x 72)

Legend: the picture palette (2.3).

```
XJXJXJXJXJXJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJXJXJXJXJXJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXXJXJXJXJXJXXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXXJX
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJACCCCCCCCCCCCCCCCCJJCCCCCCCCCCCCCCAJJJJJJJXJJJ
XJJJJJJAAAAAAAAAAAAAJJAAAAAAJJJJJJJJXJXJXJXJXJXJXJJJJJJJJJJJXJJJJJACCCCCCCCCCCCCCCCCJJCCCCCCCCCCCCCDAJXJXJXJXJJJ
XJJJJJALLLLLLLLLLLLLAAHHHHHHAJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJACCCCCCCCCCCCCCCCCJJCCCCCCCCCCCCCDAJJJJJJJXJJJ
XJJJJJALMMMMMMMMMMMXAAHIIIIJAAAJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJACCCCCCCCCCCCCCCCCJJCCCCCCCCCCCCCDAJJJJJJJXJJJ
XJJJJJALMMMMMMMMMMMXAAHIIIIJABBAAAAAAJJJJJJJJJJJXJJJJJJJJJJJXJJJJJACCCCCCCCCCCCCCCCCJJCCCCCCCCCCCCCDAJJJJJJJXJJJ
XJJJJJALMMMMMMMMMMMXAAHIIIIJAKKBBBBBBAAAAAJJJJJJXJJJJJJJJJJJXJJJJJACCCCCCCCCCCCCCCCCJJCCCCCCCCCCCCCDAJJJJJJJXJJJ
XJJJJJALMMMMMMMMMMMXAAHIIIIJAKKKKKKKKBBBBBAAAAAJXJJJJJJJJJJJXJJJJJACCCCCCCCCCCCCCCCCJJCCCCCCCCCCCCCDAJJJJJJJXJJJ
XJJJJJALXXXXXXXXXXXXAAHIIIIJAKKKKKKKKKKKKKBBBBBAAJJJJJJJJJJJXJJJJJACCCCCCCCCCCCCCCCCJJCCCCCCCCCCCCCDAJJJJJJJXJJJ
XJJJJJJAAAAAAAAAAAAAJAHIIIIJAKKKKKKKKKKKKKKKKKKBBAJJJJJJJJJJXJJJJJACCCCCCCCCCCCCCCCCJJCCCCCCCCCCCCCDAJJJJJJJXJJJ
XJJJJJJJJJJAHIJAJJJJJAHIIIIJAKKKKKKKKKKKKKKKKKKKLAJJJJJJJJJJXJJJJJACCCCCCCCCCCCCCCCCJJCCCCCCCCCCCCCDAJJJJJJJXJJJ
XXJXJXJXJXJAHIJAJJJJJAHIIIIJAKKKKKKKKKKKKKKKKKKKLAJJJJJJJJJJXXJXJXACCCCCCCCCCCCCCCCCJJCCCCCCCCCCCCCDAJJJJJJJXJJJ
XJJJJJJJJJJAHIJAJJJJJAHIIIIJAKKKKKKKKKKKKKKKKKKKLAJJJAAAAAJJXJJJJJACCCCCCCCCCCCCCCCCJJCCCCCCCCCCCCCDAJJJJJJJXJJJ
XJJJJJJJJJJAHIJAJJJJJAHIIIIJABLLLLLLKKKKKKKKKKKKLAJJAHHHHHAJXJJJJJACCCCCCCCCCCCCCCCCJJCCCCCCCCCCCCCDAJJJJJJJXJJJ
XJJJJJJJJJJAHIJAJJJJJAHIIIIJAAAAAAAABALLALLAKKKKLAXJAHIIIJAJXJJJJJAJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJAJJJJJJJXJXJ
XJJJJJJJJJJAHIJAJJJJJAHJJJJJAJJJJJJJAAAAAAAABLALLAJJAHIIIJAJXJJJJJAJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJAJJJJJJJXJJJ
XJJJJJJJJJJAHIJAJJJJJJAAAAAAJJJJJJJJXJJJJJJJAAAAAJJJAHIIIJAJXJJJJJACCCCCCCCCCCCCCCCCJJCCCCCCCCCCCCCDAJJJJJJJXJJJ
XJJJJJJJJJJAHIJAJJJJJJJJXJJJJJJJJJJJXXJXJXJXJXJXXJJJAHIIIJAJXJJJJJACCCCCCCCCCCCCCCCCJJCCCCCCCCCCCCCDAXJXJXJXXJJJ
XJJJJJJJJJJAHIJAJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJAHIIIJAJXJJJJJACCCCCCCCCCCCCCCCCJJCCCCCCCCCCCCCDAJJJJJJJXJJJ
XJJJJJJJJJJAHIJAJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJAHIIIJAJXJJJJJACCCCCCCCCCCCCCCCCJJCCCCCCCCCCCCCDAJJJJJJJXJJJ
XJJJJJJJJJJAHIJAJJJJJJJJXJXJXJXJXJXJXJJJJJJJJJJJXJJJAHIIIJAJXJJJJJACCCCCCCCCCCCCCCCCJJCCCCCCCCCCCCCDAJJJJJJJXJJJ
XJJJJJJJJJJAHIJAJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJAHIIIJAJXJJJJJACCCCCCCCCCCCCCCCCJJCCCCCCCCCCCCCDAJJJJJJJXJJJ
XJJJJJJJJJJAHIJAJJJJAAAAAAAAAJJJJJJJXJJJJJJJJJJJXJJJAAAAAAAAAAAAAAAAAAAAAAAACCCCCCCCJJCCCCCCCCCCCCCDAJJJJJJJXJJJ
XJJJJJJJJJJAHIJAJXJAHHHHHHHHHAJJJJJJXJJJJJJJJJJJXJJJAHHHHHHHHHHHHHHHHHAHHHHHACCCCCCCJJCCCCCCCCCCCCCDAJJJJJJJXJJJ
XJJJJJJJJJJAHIJAJJJAHIIIIIIIJAJJJJJJXJJJJJJJJJJJXJJJAHIIIIIIIIIIIIIIIIAHIIIJACCCCCCCJJCCCCCCCCCCCCCDAJJJJJJJXJJJ
XJJJJJJJJJJAHIJAJJJAHIIIIIIIJAJJJJJJXJJAAJJJJJJJXJJJAHJJJJJJJJJJJJJJJJAHIIIJADDDDDDDJJDDDDDDDDDDDDDDAJJJJJJJXJJJ
XJXJXJXJXJXAHIJAJJJAHIIIIIIIJAJJJJJAAAAHHAJJJJJJXJJJAAAAAAAAAAAAAAAAAAAHIIIJAAAAAAAAAAAAAAAAAAAAAAAAJJJJJJJJXJJJ
XJJJJJJJJJJAHJAJJJJAHIIIIIIIJAJJAAAHHHHIIHAJJJJJXJJJAHIIIJAJXJJJJJJJJJAHIIIJAJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJAAJJJJJAHIIIIIIIJAAAHHHIIIIJJJAJJJJJXJJJAHIIIJAJXJJJJJJJJJAHIIIJAJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJAHIIIIIIIJAHHIIIIJJJAAAJJJJJJXXJXAHIIIJAXXJJJJJJJJJAHIIIJAJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXXJX
XJJJJJJJJJJJXJJJJJJAHIIIIIIIJAIIJJJJAAAJJJJJJJJJXJJJAHIIIJAJXJJJJJJJJJAHIIIJAJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJAHIIIIIIIJAJJAAAAXJJJJJJJJJJJXJJJAHIIIJAJXJJJJJJJJJAHIIIJAJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJAHIIIIIIIJAAAJJJJXJXJXJXJXJXJXJJJAHIIIJAJXJJJJJJJJJAHIIIJAJJJJJJJXJJJJJJJJJJJXJXJXJXJXJXJXJJJ
XJJJJJJJJJJJXJJJJJJAHJJJJJJJJAJJJJJJXJJJJJJJJJJJXJJJAHIIIJAJXJJJJJJJJJAHIIIJAJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJAAAAAAAAAJJJJJJJXJJJJJJJNNNNNNNJAHIIIJAJXJJJJJJJJJAHIIIJAJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJAAHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHAAJXJJJ
XJJAHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHAAAAAHHHHHHHHHHHHHAAAAAHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHAXJJJ
XJJAHIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIJAXJJJ
XJJAHIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIJAXJJJ
XJJAHIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIJAXJJJ
XJJAHIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIJAXJJJ
XXJAHIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIJAXJJJ
XJJAHJJJJJJAAAAAJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJAAAAAJJJJJJJAXJJJ
XJJJAAAAAAAIIIIIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAIIIIIAAAAAAAJXJJJ
XJJJJJJJJJAIJJJXAJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJXJXJXJXJXJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJAIJJJXAJJJJJJJXJXJ
XJJJJJJJJJAIJJJXAJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJAIJJJXAJJJJJJJXJJJ
XJJJJJJJJJAIJJJXAJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJAIJJJXAJJJJJJJXJJJ
XJJJJJJJJJAIJJJXAJJJJJJJXJJJJJJJJJJJXXJXJXJXJXJXXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJAIJJJXAXJXJXJXXJJJ
XJJJJJJJJJAIJJJXAJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJAIJJJXAJJJJJJJXJJJ
XJJJJJJJJJAIJJJXAJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJAIJJJXAJJJJJJJXJJJ
XJJJJJJJJJAIJJJXAJJJJJJJXJXJXJXJXJXJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJXJXJXJXJAIJJJXAJJJJJJJXJJJ
XJJJJJJJJJAIJJJXAJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJAIJJJXAJJJJJJJXJJJ
XJJJJJJJJJAIJJJXAJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJAIJJJXAJJJJJJJXJJJ
XJJJJJJJJJAIJJJXAXJXJXJXXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXXJXJXJXJXJXXJJJJJJJJJAIJJJXAJJJJJJJXJJJ
XJJJJJJJJJAIJJJXAJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJAIJJJXAJJJJJJJXJJJ
XJJJJJJJJJAIJJJXAJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJAIJJJXAJJJJJJJXJJJ
XJXJXJXJXJAIJJJXAJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJXJXJXJXJXJXJJJJJJJJJJJXJJJJJJJJJAIJJJXAJJJJJJJXJJJ
XJJJJJJJJJAIJJJXAJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJAIJJJXAJJJJJJJXJJJ
XJJJJJJJJJAIJJJXAJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJAIJJJXAJJJJJJJXJJJ
XJJJJJJJJJAIJJJXAJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXXJXJXJXJXJXXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJAIJJJXAJJJJJJJXXJX
XJJJJJJJJJAIJJJXAJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJAIJJJXAJJJJJJJXJJJ
XJJJJJJJJJAIJJJXAJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJAIJJJXAJJJJJJJXJJJ
XJJJJJJJJJAIJJJXAJJJJJJJXJJJJJJJJJJJXJXJXJXJXJXJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJAIJJJXAJXJXJXJXJJJ
XJJJJJJJJJAIJJJXAJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJAIJJJXAJJJJJJJXJJJ
XJJJJJJJJJAIJJJXAJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJAIJJJXAJJJJJJJXJJJ
XJJJJJJJJJAIJJJXAJJJJJJJXXJXJXJXJXJXXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXXJXJXJXJXAIJJJXAJJJJJJJXJJJ
XJJJJJJJJJAIJJJXAJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJAIJJJXAJJJJJJJXJJJ
XJJJJJJJJJAIXXXXAJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJAIXXXXAJJJJJJJXJJJ
```

#### pic_workshop_table (48 x 28)

Legend: the picture palette (2.3).

```
XJJJJJJJXJJJJJJJXJJJJJJJXJJJJJJJXJJJJJJJXJJJJJJJ
XJAAAAAAXJJJJJJJXJJJJJJJXJJJAAAAAAAAAAAAAAAJJJJJ
XALLLLLLAJJJJJJJXJJJJJJJXJJACCCCCCCCJCCCCCCAJJJJ
XALMMMMXAJJJJJJJXJJJJJJJXJJACCCCCCCCJCCCCCDAJJJJ
XALXXXXXAJJJJJJJXJJJJJJJXJJACCCCCCCCJCCCCCDAJJJJ
XJAAAAAAXJJJJJJJXJJJJJJAXJJACCCCCCCCJCCCCCDAJJJJ
XJJJAHJAXJJJJJJJXJJJJJAHAJJACCCCCCCCJCCCCCDAJJJJ
XJJJAHJAXJJJJJJJXJJJJJAHAJJAJJJJJJJJJJJJJJJAJJJJ
XJJJAHJAXJJJJJJJXJJJJJAHAJJACCCCCCCCJCCCCCDAJJJJ
XJJJAHJAAAAAJJJJXJJJJJAAAAAAAAAACCCCJCCCCCDAJJJJ
XJJJAHJAHHHHAJJJAAJJJJAHHHHHHAHHADDDJDDDDDDAJJJJ
XJJJAHJAHIIJAAAAHHAJJJAHJJJJJAHJAAAAAAAAAAAJJJJJ
XJJJAHAAHIIJAHHHIJAJJJAAAAAAAAHJAJJJJJJJXJJJJJJJ
XJJJJAJAHIIJAJJJJAJJJJAHAJJJJAHJAJJJJJJJXJJJJJJJ
XAAAAAAAHJJJAAAAAAAAAAAHAAAAAAHJAAAAAAAAAAAAAAJJ
AHHHHHHHAAAAAHHHHHHHHHHAHHHHHHAAHHHHHHHHHHHHHHAJ
AHIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIJAJ
AHJJAAAJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJAAAJJJAJ
XAAAIIIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAIIIAAAJJ
XJJAIJXAXJJJJJJJXJJJJJJJXJJJJJJJXJJJJJJAIJXAJJJJ
XJJAIJXAXJJJJJJJXJJJJJJJXJJJJJJJXJJJJJJAIJXAJJJJ
XJJAIJXAXJJJJJJJXJJJJJJJXJJJJJJJXJJJJJJAIJXAJJJJ
XJJAIJXAXJJJJJJJXJJJJJJJXJJJJJJJXJJJJJJAIJXAJJJJ
XJJAIJXAXJJJJJJJXJJJJJJJXJJJJJJJXJJJJJJAIJXAJJJJ
XJJAIJXAXJJJJJJJXJJJJJJJXJJJJJJJXJJJJJJAIJXAJJJJ
XJJAIJXAXJJJJJJJXJJJJJJJXJJJJJJJXJJJJJJAIJXAJJJJ
XJJAIJXAXJJJJJJJXJJJJJJJXJJJJJJJXJJJJJJAIJXAJJJJ
XJJAIXXAXJJJJJJJXJJJJJJJXJJJJJJJXJJJJJJAIXXAJJJJ
```

#### pic_smithy_zoom (112 x 72)

Legend: the picture palette (2.3).

```
XJXJXJXJXJXJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJXJXJXJXJXJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
KKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKAJJXJJJJJJJJJJJXXJXJXJXJXJXXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJAAAAJJJJJJXXJX
LLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMAJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJAAAAAAAAAJJJJJXJJJJJJJJJJAAAHHHHAJJJJJXJJJ
KLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMAJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJALLLLLLLLLAJJJJXJJJJJJJJAAHHHIIIIHAJJJJXJJJ
KLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMAJJJXJXJXJXJXJXJXJJJJJJJJJJJXJJJJJJJJALMMMMMMMXAJJJJXJJJJJAAAHHIIIIIIIJAXJXJXJJJ
KLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMAJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJALMMMMMMMXAJJJJXJJAAAHHHIIIIIIJJJAJJJJJXJJJ
LLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMAJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJALMMMMMMMXAJJJJAAAHHHIIIIIIJJJAAAJJJJJJXJJJ
KLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMAJXJXXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJALMMMMMMMXAJAAAHHHIIIIIIJJJAAAJJJJJJJJJXJJJ
KLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMAJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJALMMMMMMMXAAHHHIIIIIIJJJAAAXJJJJJJJJJJJXJJJ
KLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMAJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJALMMMMMMMXAHIIIIIIIJJAAAJJJXJJJJJJJJJJJXJJJ
LLLLLLLLLLLLLLLLLLLLLLLLLLLLLMAJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJALMMMMMMMXAIIIIIJJJAAJJJJJJXJJJJJJJJJJJXJJJ
KLLLLLLLLLLLLLLLLLLLLLLLLLLLLMAJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJALMMMMMMMXAIIJJJAAAJJJJJJJJXJJJJJJJJJJJXJJJ
KLLLLLLLLLLLLLLLLLLLLLLLLLLLMAJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJALMMMMMMMXAJJAAAJJJJJJJJJJJXJJJJJJJJJJJXJJJ
KLLLLLLLLLLLLLLLLLLLLLLLLLLLMAJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXXJXJXJXJALMMMMMMMXAAAJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
LLLLLLLLLLLLLLLLLLLLLLLLLLLLMAJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJALMMMMMMMXAJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
KLLLLLLLLLLLLLLLLLLLLLLLLLLMAJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJALMMMMMMMXAJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
KLLLLLLLLLLLLLLLLLLLLLLLLLLMAJJJJJJJXJJJJJJJJJJJXJXJXJXJXJXJXJJJJJJJJALMMMMMMMXAJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJXJ
KLLLLLLLLLLLLLLLLLLLLLLLLLLMAJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJALXXXXXXXXAJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
KLLLLLLLLLLLLLLLLLLLLLLLLLMAJJJJJJJJXJJJJJJJJJJJXJJJJNOJJJJJXJJJJJJJJJAAAAAAAAAJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
KMMMMMMMMMMMMMMMMMMMMMMMMMMAJJJJJJJJXXJXJXJXJXJXXJJJJOJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXXJXJXJXJXJXXJJJ
AAAAAAAAAAAAAAAAAAAAAAAAAAAJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJONOJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJXJXJXJXJXJXJJJOJJJJJJJXJJJJJJJJJJJXONOJJJJJJJJXJJJJJJJJJJJXJXJXJXJXJXJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJOJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXXJXJXJXJXJXXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXXJXJXJXJXJXXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
KKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKAJJJXJJJJJJJJJJNOJJJJJJJJJJJXJXJXJXJXJXJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMJJJXJJJJJJJJJJOXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
KLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMAJJJXJJJJJJJJJJJXJJJJAAAAAAAAAAAAAAAAAAAAAAAJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
KLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMANOJXJJJJJJJJJJJXXJXANNNNNNNNNNNNNNNNNNNNNNNAJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXXJX
KLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMAOJJXJJJJJJJJJJJXJJJANOOOOOOOOOOOOOOOOOOOOOSAJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
KLLAAAAAAAAAAAAAAAAAAAAAALLLLLLMAJJJXJJJJJJJJJJJXJJJANOOOOOOOOOOOOOOOOOOOOOSAJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
KLAXXXXXXXXXXXXXXXXXNNXXXALLLAAAAAAAAAAAAAAAAAAAAAAAANSSSSSSSSSSSSSSSSSSSSSSAAAAAAAAAAAJJJJJJJJJXJXJXJXJXJXJXJJJ
MMMMMMMMMMMMMMMMMMMMMMMMMMMMALLLLLLLLLLLLLLLLLLLLLLLLAAAAAAAAAAAAAAAAAAAAAAALLLLLLLLLLLAJJJJJJJJXJJJJJJJJJJJXJJJ
KLAXXXXXXXNONXXXXXXXNSXXXALLLAAALXMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMXAJJJJJJJJXJJJJJJJJJJJXJJJ
KLAXXXXXXXNOSXXXXXXNOSXXXALLLLLMAALXMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMXAJXJXJXJXXJJJJJJJJJJJXJJJ
KLAXXXXXXNOOONXXXXXNOSXXXALLLLLMAJAALXXMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMXAJJJJJJJJXJJJJJJJJJJJXJJJ
KLAXXXXXXNOOOSXXXXNOOSXXXALLLLLMAJJJAAALXMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMXAJJJJJJJJXJJJJJJJJJJJXJJJ
KLAXXXXXNOOOOONXXXNOOONXXALLLLLMAJJJXJJAALXMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMXAJJJJJJJJXJJJJJJJJJJJXJJJ
MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMJJJXJJJJAALXXMMMMMMMMMMAAAAAAAAAAAAAAAAAAAAMMMMMMMMMMXAJJJJJJJJXJJJJJJJJJJJXJJJ
KLAXXXXXNOOOOOOSXNOOOOSXXALLLLLMAJJJXJJJJJJAAALXMMMMMMMALLLLLLLLLLLLLLLLLLLLAXXXXXXXXXXAJJJJJJJJXJJJJJJJJJJJXJJJ
KLAXXXXNOOOOOOOONOOOOOSXXALLLLLMAJJJXJJJJJJJJJAALXXXXXXALMMMMMMMMMMMMMMMMMMXAAAAAAAAAAAJJJJJJJJJXJJJJJJJJJJJXJJJ
KLAXXXXNOOOOOOOOOOOOOOSXXALLLLLMAJJJXJJJJJJJJJJJAAAAAAAALMMMMMMMMMMMMMMMMMMXAJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
KLAXXXNOOOOOOOOOOOOOOOSXXALLLLLMAJJJXJJJJJJJJJJJXJJJJJJALMMMMMMMMMMMMMMMMMMXAJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
KLAXXXNNNNNNNNNNNNNNNNSXXALLLLLMAJJJXJJJJJJJJJJJXJXJXJXALMMMMMMMMMMMMMMMMMMXAJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJXJ
MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMJJJXJJJJJJJJJJJXJJJJJJALMMMMMMMMMMMMMMMMMMXAJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
KLAXXNNNNNNNNNNNNNNNNOOSXALLLLLMAJJJXJJJJJJJJJJJXJJJJJJALMMMMMMMMMMMMMMMMMMXAJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
KLAXXNNNNNNNNNNNNNNNNOOSXALLLLLMAJJJXXJXJXJXJXJXXJJJJJJALMMMMMMMMMMMMMMMMMMXAJJJJJJJXJJJJJJJJJJJXXJXJXJXJXJXXJJJ
KLAXXNNNNNNNNNNNNNNNNOOSXALLLLLMAJJJXJJJJJJJJJJJXJJJJJJALMMMMMMMMMMMMMMMMMMXAJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
KLAXXNNOOOOOOOOOOOOOOOOSXALLLLLMAJJJXJJJJJJJJJJAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAJJJJJJJJJJJXJJJJJJJJJJJXJJJ
KLLAANSSSSSSSSSSSSSSSSSSALLLLLLMAJXJXJJJJJJJJJALLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLAXJXJXJXJXJXJJJJJJJJJJJXJJJ
MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMJJJXJJJJJJJJJALMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMXAJJJJJJJJJJXJJJJJJJJJJJXJJJ
KLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMAJJJXJJJJJJJJJALMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMXAJJJJJJJJJJXJJJJJJJJJJJXJJJ
KLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMAJJJXJJJJJJJJJALMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMXAJJJJJJJJJJXJJJJJJJJJJJXJJJ
KLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMAJJJXJJJJJJJJJALMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMXAJJJJJJJJJJXJJJJJJJJJJJXJJJ
KLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMAJJJXJJJJJJJJJALMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMXAJJJJJJJJJJXJJJJJJJJJJJXJJJ
KLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMAJJJXJJJJJJJJJALXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAJJJJJJJJJJXJJJJJJJJJJJXJJJ
MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAMMMMMMMMMMMMMMMMMMMMMMMMMMM
MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMX
MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMX
MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMX
MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMX
MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMX
MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMX
MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMX
MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMX
MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMX
MXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
```

#### pic_smithy_table (48 x 28)

Legend: the picture palette (2.3).

```
AAAAAAAAAAAAAAJJXJJJJJJJXJJJJJJJXJJJJJJJXJAAJJJJ
KKKKKKKKKKKKKKAJXJJJJJJJXJJJJJAAAAJJJJJAAAHHAJJJ
KLLLLLLLLLLLLMAJXJJJJJJJXJJJJALLLLAJAAAHHHIJAJJJ
KLLLLLLLLLLLMAJJXJJJJJJJXJJJJALMMXAAHHHJJJJAJJJJ
KLLLLLLLLLLLMAJJXJJJJJJJXJJJJALMMXAHJJJAAAAJJJJJ
KLLLLLLLLLLLMAJJXJJJJJJJXJJJJALMMXAJAAAJXJJJJJJJ
KLLLLLLLLLLMAJJJXJJJJJJJXJJJJALXXXAAJJJJXJJJJJJJ
KMMMMMMMMMMMAJJJXJJJJJJNXJJJJJAAAAJJJJJJXJJJJJJJ
AAAAAAAAAAAAJJJJXNJJJJJJXJJJJJJJXJJJJJJJXJJJJJJJ
XJJJJJJJXJJJJJJJXJJJJJJJXJJJJJJJXJJJJJJJXJJJJJJJ
AAAAAAAAAAAAAJJJXJJJJJJJXJJJJJJJXJJJJJJJXJJJJJJJ
KKKKKKKKKKKKKAJJXJJJNJJAAAAAAAAAXJJJJJJJXJJJJJJJ
KLLLLLLLLLLLMAJJXJJJJJANNNNNNNNNAJJJJJJJXJJJJJJJ
KAAAAAAAAAALMAJJXJJJJJANSSSSSSSSAJJJJJJJXJJJJJJJ
AXXXXXXXXXXAMAJAAAAAAAAAAAAAAAAAAAAAAJJJXJJJJJJJ
AXXXNNXXNXXAMAALLLLLLLLLLLLLLLLLLLLLLAJJXJJJJJJJ
AXXXNSXXNNXAMAJAALXXMMMMAAAAAAAAMXXXXAJJXJJJJJJJ
AXXNOONNOSXAMAJJXAAALXXALLLLLLLLAAAAAJJJXJJJJJJJ
AXXNOOOOOSXAMAJJXJJJAAAALMMMMMMXAJJJJJJJXJJJJJJJ
AXNNNNNNNSXAMAJJXJJJJJJALMMMMMMXAJJJJJJJXJJJJJJJ
AXNOOOOOOSXAMAJJXJJJAAAAAAAAAAAAAAAAJJJJXJJJJJJJ
KAAAAAAAAAALMAJJXJJALLLLLLLLLLLLLLLLAJJJXJJJJJJJ
KLLLLLLLLLLLMAJJXJJALMMMMMMMMMMMMMMXAJJJXJJJJJJJ
KMMMMMMMMMMMMAJJXJJALXXXXXXXXXXXXXXXAJJJXJJJJJJJ
MMMMMMMMMMMMMMMMMMMMAAAAAAAAAAAAAAAAMMMMMMMMMMMM
MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMX
MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMX
MXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
```

#### pic_militia_zoom (112 x 72)

Legend: the picture palette (2.3).

```
CCCCCCCCCCCCCCCCCCCCCABBBAABBAABBBACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCABBBAABBAABBBACCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCABLACABBAABKBACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCABKLAABLACABLACCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCABBACABBAABLACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCABLAABLACABLACCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCABBAABKBAAACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAAABKLAABLACCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCABBAABLAAACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAAABLAABLACCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCABBAAAAIHACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIAAAABLACCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCABKBAHIIJACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIJABKLACCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCABACAHIIHACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIJACABACCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCACCCAHIIHACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIJACCCACCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIHACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIJACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIHACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIJACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIHACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIJACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIIHACCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIIJACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIIHACCCCCCCCCCCCCCCCCCCCCCCCCCAHIIIJACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIJACCCCCCCCCCCCCCCCCCCCCCCCCCAHIIJACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIHACCCCCCAAAAAAAAAAAACCCCCCAHIIJACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIHACCAAAHHHHHHHHHHHHAAACCAHIIJACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIHAAHHHIIIBBKBBBIIIHHHAAHIIJACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHAAHHIIIIIIBBBBBBIIIIIIHHAAJACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHHIIIIIIIIBBBBBBIIIIIIIIHHACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAAHIIIIIIIISSBBBBBBSSIIIIIIIIHAACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHHIIIIIISSSSSBBBBBBSSSSSIIIIIIHHACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIIIIISSSSSSSBBBBBBSSSSSSSIIIIIIHACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIIIISSSSSSSSSBBBBBBSSSSSSSSSIIIIIHACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIKIISSSSSSSSSSBBBBBBSSSSSSSSSSIIKIIHACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIIISSSSSSSSSSSBBBBBBSSSSSSSSSSSIIIIJACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIIISSSSSSSSSSSSBBBBBBSSSSSSSSSSSSIIIIHACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIIISSSSSSSSSSSSSBBBBBBSSSSSSSSSSSSSIIIIHACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIISSSSSSSSSSSSSSBBBBBBSSSSSSSSSSSSSSIIIJACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIIISSSSSSSSSSSSSSBBBBBBSSSSSSSSSSSSSTIIIIHACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIISSSSSSSSSSSSSSSBBBBBBSSSSSSSSSSSSSSSIIIJACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIIISSSSSSSSSSSSSSSBBBBBBSSSSSSSSSSSSSSTIIIIHACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCDDDDDDDDDDDDDDDCCAHIIISSSSSSSSSSSSSSSSBBBBBBSSSSSSSSSSSSSSSSIIIJADDDDDDDCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCDDDDDDFFFFFFFFFFFFFFFDAHIIIISSSSSSSSSSSSSSSSBBBBBBSSSSSSSSSSSSSSSTIIIIHAFFFFFFDDDDDDDCCCCCCCCCCCCCCCCCC
CCCCCCDDDFFFFFFFFFFFFFFFFFFFFFFAHIIISSSSSSSSSSSSSSSSSBBAABBSSSSSSSSSSSSSSSSSIIIJAFFFFFFFFFFFFFDDDDCCCCCCCCCCCCCC
CCCDDDFFFFFFFFFFFFFFFFFFFFFFFFFAHIIISSSSSSSSSSSSSSSSSAABBAASSSSSSSSSSSSSSSSTIIIJAFFFFFFFFFFFFFFFFFDDDCCCCCCCCCCC
CDDFFFFFFFFFFFFFFFFFFFFFFFFFFFFAHIIISSSSSSSSSSSSSSSSABBKKBBASSSSSSSSSSSSSSSTIIIJAFFFFFFFFFFFFFFFFFFFFDDDCCCCCCCC
DFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFAHIIISSSSSSSSSSSSSSSABKKKKKKBASSSSSSSSSSSSSSTIIIJAFFFFFFFFFFFFFFFFFFFFFFFDDCCCCCC
DFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFAHIIISSSSSSSSSSSSSSABKKKKKKKKBASSSSSSSSSSSSSTIIIJAFFFFFFFFFFFFFFFFFFFFFFFFFDCCCCC
DFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFAHIIISSSSSSSSSSSSSSABKKKKKKKKLASSSSSSSSSSSSSTIIIJAFFFFFFFFFFFFFFFFFFFFFFFFFFDDCCC
DFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFAHKIISSSSSSSSSSSSSSABKKKKKKKKLASSSSSSSSSSSSSTIIKJAFFFFFFFFFFFFFFFFFFFFFFFFFFFFDCC
DFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFAHIIISSSSSSSSSSSSSSABKKKKKKKKLASSSSSSSSSSSSSTIIIJAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFDC
DFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFAHIIISSSSSSSSSSSSSSSABKKKKKKLASSSSSSSSSSSSSSTIIIJAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFGC
DFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFAHIIISSSSSSSSSSSSSSSABKKKKKKLASSSSSSSSSSSSSSTIIIJAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFD
DFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFAHIIISSSSSSSSSSSSSSSSABLLLLLASSSSSSSSSSSSSSSTIIIJAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
DFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFAHIIISSSSSSSSSSSSSSSSSAAAAAASSSSSSSSSSSSSSSSTIIIJAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
DFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFAHIIISSSSSSSSSSSSSSSSSBBBBBBSSSSSSSSSSSSSSSSTIIIJAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
DFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFAHIIISSSSSSSSSSSSSSSSBBBBBBSSSSSSSSSSSSSSSTIIIJAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
DFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFAHIIISSSSSSSSSSSSSSSSBBBBBBSSSSSSSSSSSSSSSTIIIJAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
DFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFAHIIIISSSSSSSSSSSSSSSBBBBBBSSSSSSSSSSSSSSTIIIIJAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
DFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFAHIIISSSSSSSSSSSSSSSBBBBBBSSSSSSSSSSSSSSTIIIJAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
DFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFAHIIIISSSSSSSSSSSSSSBBBBBBSSSSSSSSSSSSSTIIIIJAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
DFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFAHIIIISSSSSSSSSSSSSBBBBBBSSSSSSSSSSSSTIIIIJAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
DFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFAHIIIISSSSSSSSSSSSSBBBBBBSSSSSSSSSSSSTIIIIJAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
DFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFAHAHIIIISSSSSSSSSSSSBBBBBBSSSSSSSSSSSTIIIIJAHAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
DFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFAHIAHIIIISSSSSSSSSSSBBBBBBSSSSSSSSSSTIIIIJAIJAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
DFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFAHIIJAHIKIISTSSSSSSSSBBBBBBSSSSSSSSTTIIKIJAHIIHAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
DFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFAHIIJAFAHIIIIISTSSSSSSBBBBBBSSSSSSTTIIIIIJAFAHIIHAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
DFFFFFFFFFFFFFFFFFFFFFFFFFFFFFAHIIJAFFFAHIIIIIISTSSSSBBBBBBSSSSTTIIIIIIJAFFFAHIIHAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAHIIJAAAAAAAHIIIIIIISTTTBBBBBBTTTTIIIIIIIJAAAAAAAHIIHAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
EEEEEEEEEEEEEEEEEEEEEEEEEEEEAHIIJAEEEEEEEAHJIIIIIIIIIBBBBBBIIIIIIIIIJJAEEEEEEEAHIIHAEEEEEEEEEEEEEEEEEEEEEEEEEEEE
EFFFFFFFFFFFFFFFFFFFFFFFFFFAHIIJAFFFFFFFFFAAHJIIIIIIIBBBBBBIIIIIIIJJAAFFFFFFFFFAHIIHAFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFAHIIIJAFFFFFFFFFFFAAHJIIIIIBBBKBBIIIIIJJAAFFFFFFFFFFFAHIIIHAFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFAHIIIJAFFFFFFFFFFFFFFAAHJJJIIIIIIIIJJJJAAFFFFFFFFFFFFFFAHIIIHAFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFAHIIJAFFFFFFFFFFFFFFFFFAAAAHJJJJJJJAAAAFFFFFFFFFFFFFFFFFAHIIJAFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFAHIIJAFFFFFFFFFFFFFFFFFFFFFFAAAAAAAAFFFFFFFFFFFFFFFFFFFFFFAHIIHAFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFAHIIJAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFAHIIHAFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFAHIIJAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFAHIIHAFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFAHIIJAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFAHIIHAFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFAHIIJAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFAHIIHAFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFAHIIJAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFAHIIJAFFFFFFFFFFFFFFFFFFFG
EGGGGGGGGGGGGGGGGGGGAHJJAGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGAHJJAGGGGGGGGGGGGGGGGGGGG
```

#### pic_militia_table (48 x 28)

Legend: the picture palette (2.3).

```
CCCCCCCCCBBCBABCCCCCCCCCCCCCCCCCCBABCBBCCCCCCCCC
CCCCCCCCCCBBHBHACCCCCCCCCCCCCCCCAHBHBLCCCCCCCCCC
CCCCCCCCCCCBBHIHACCCCCCCCCCCCCCAHIJBLCCCCCCCCCCC
CCCCCCCCCCCCCAHIHACCCCCCCCCCCCAHIJACCCCCCCCCCCCC
CCCCCCCCCCCCCCAHIHACCCCCCCCCCAHIJACCCCCCCCCCCCCC
CCCCCCCCCCCCCCCAHIHACAAAAAACAHIJACCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCAHIAAHHHHHHAAIJACCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCAAHHIIIIIIHHAACCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCAHIIISBBBIIIHACCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCAHIISSSBBBSSIIHACCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCAHIISSSSBBBSSSIIHACCCCCCCCCCCCCCC
CCCCCCCCCCCCCCAHIISSSSSBBBSSSSIIHACCCCCCCCCCCCCC
CCCCCCCCCCCCCCAHISSSSSSBBBSSSSSIJACCCCCCCCCCCCCC
CCCCCCCCCCCCCCAHISSSSSAAAASSSSTIJACCCCCCCCCCCCCC
CCDDDDDDDDDDDDAHISSSSABBBBASSSTIJADDDDDDDDDCCCCC
DDFFFFFFFFFFFAHISSSSSABKKLASSSSSIHAFFFFFFFFDDDCC
DFFFFFFFFFFFFFAHISSSSABKKLASSSTIJAFFFFFFFFFFFFDC
DFFFFFFFFFFFFFAHISSSSSABLASSSSTIJAFFFFFFFFFFFFFD
DFFFFFFFFFFFFFAHISSSSSSAABSSSSTIJAFFFFFFFFFFFFFG
DFFFFFFFFFFFFFAHIISSSSSBBBSSSTIIJAFFFFFFFFFFFFFG
DFFFFFFFFFFFFFAAHISSSSSBBBSSSTIJAAFFFFFFFFFFFFFG
DFFFFFFFFFFFFAHAHIISTSSBBBSTTIIJAHAFFFFFFFFFFFFG
AAAAAAAAAAAAAHIJAHJIISTBBBTIIJJAHIHAAAAAAAAAAAAA
EEEEEEEEEEEAHIJAEAAHIIIBBBIIJAAEAHIHAEEEEEEEEEEE
EFFFFFFFFFAHIJAFFFFAHJJJJJJJAFFFFAHIHAFFFFFFFFFG
EFFFFFFFFAHIJAFFFFFFAAAAAAAAFFFFFFAHIHAFFFFFFFFG
EFFFFFFFAHIJAFFFFFFFFFFFFFFFFFFFFFFAHIHAFFFFFFFG
EGGGGGGGAHJAGGGGGGGGGGGGGGGGGGGGGGGGAHJAGGGGGGGG
```

#### pic_remodel_zoom (112 x 72)

Legend: the picture palette (2.3).

```
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHACCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIIIIIIIIIIIIIIIIIIIIIIIIIIIIJACCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJACCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAAAAAAAAAAAAAJJJJJJJJAAAAAAAAAAACCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCACCCCCCCCCJJJJJJJIIJACCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCACCCCCCCCCCCCCCAHJJJACCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAACCCCCACAACCCCCCCCCCCAHIIJACCCCCCCCCCCCC
CCCCCCCCCCCCAAAAAAAAAAACAAAAAAAAAAACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHHACCCCAAHHACCCCCCCCCCAHIIJACCCCCCCCCCCCC
CCCCCCCCCCCAKKKKKKKKKKKAKKKKKKKKKKKACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIJACCCCAHJACCCCCCCCCCCAHIIJACCCCCCCCCCCCC
CCCCCCCCCCCAKLLLLLLLLLMAKLLLLLLLLLMACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHJACCCCCAHJACCCCCCCCCCCAHIIJACCCCCCCCCCCCC
CCCCCCCCCCCAKLLLLLLLLLMAKLLLLLLLLLMACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHJACCCCCAHJACCCCCCCCCCCAHIIJACCCCCCCCCCCCC
CCCCCCCCCCCAKLLLLLLLLLMAKLLLLLLLLLMACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHJACCCCCAHJACCCCCCCCCCCAHIIJACCCCCCCCCCCCC
CCCCCCCCCCCAKLLLLLLLLLMAKLLLLLLLLLMACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHJACCCCCAHJACCCCCCCCCCCAHIIJACCCCCCCCCCCCC
CCCCCCCCCCCAKLLLLLLLLLMAKLLLLLLLLLMACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHJJJJJJJAJJACCCCCCCCCCCAHIIJACCCCCCCCCCCCC
CCCCCCCCCCCAKMMMMMMMMMMAKMMMMMMMMMMACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHJACCCCCAAJACCCCCCCCCCCCAHIIJACCCCCCCCCCCCC
CCCCCCAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACCCCCCCCCCCCCCCCCCCCCCCCCCCAHJACCCCCAAJACCCCCCCCCCCCAHIIJACCCCCCCCCCCCC
CCCCCAKKKKKKKKKKKAKKKKKKKKKKKAKKKKKKKKKKKACCCCCCCCCCCCCCCCCCCCCCCCCCAHJACCCCCAAJACCCCCCCCCCCCAHIIJACCCCCCCCCCCCC
CCCCCAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMACCCCCCCCCCCCCCCCCCCCCCCCCCAHJACCCCCAAJACCCCCCCCCCCCAHIIJACCCCCCCCCCCCC
CCCCCAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMACCCCCCCCCCCCCCCCCCCCCCCCCCAHJACCCCCAAJACCCCCCCCCCCCAHIIJACCCCCCCCCCCCC
CCCCCAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMACCCCCCCCCCCCCCCCCCCCCCCCCCAHJJAAAAAAAAAAAACCCCCCCCCAHIIJACCCCCCCCCCCCC
CCCCCAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMACCCCCCCCCCCCCCCCCCCCCCCCCAHJAAOOOOOOOOOOOOACCCCCCCCAHIIJACCCCCCCCCCCCC
CCCCCAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMACCCCCCCCCCCCCCCCCCCCCCCCCAHJAAOHHHHHHHHHHIACCCCCCCCAHIIJACCCCCCCCCCCCC
CCCCCAKMMMMMMMMMMAKMMMMMMMMMMAKMMMMMMMMMMACCCCCCCCCCCCCCCCCCCCCCCCCAHJAAOHHHHHHHHHHIACCCCCCCCAHIIJACCCCCCCCCCCCC
CCCCCCAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACAAAAAAAAAAACCCCCCCCAHJAAOHHHHHHHHHHIACCCCCCCCAHIIJACCCCCCCCCCCCC
CCCCCCCCCCCAKKKKKKKKKKKAKKKKKKKKKKKAKKKKKKKKKKKAKKKKKKKKKKKACCCCCCCAHJJAOHHHHHHHHHHIACCCCCCCCAHIIJACCCCCCCCCCCCC
CCCCCCCCCCCAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMACCCCCCAHJACAOHHHHHHHHHHIACCCCCCCCAHIIJACCCCCCCCCCCCC
CCCCCCCCCCCAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMACCCCCCAHJACAOHHHHHHHHHHIACCCCCCCCAHIIJACCCCCCCCCCCCC
CCCCCCCCCCCAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMACCCCCCAHJACAOIIIIIIIIIIIACCCCCCCCAHIIJACCCCCCCCCCCCC
CCCCCCCCCCCAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMACCCCCCAHJACCAAAAAAAAAAAACCCCCCCCCAHIIJACCCCCCCCCCCCC
CCCCCCCCCCCAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMACCCCCCAHJACCCCCAHJACCCCCCCCCCCCCCAHIIJACCCCCCCCCCCCC
CCCCCCCCCCCAKMMMMMMMMMMAKMMMMMMMMMMAKMMMMMMMMMMAKMMMMMMMMMMACCCCCCAHJJJJJJJJJJACCCCCCCCCCCCCCAHIIJACCCCCCCCCCCCC
CCCCCCAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAHJACCCCCAHJACCCCCCCCCCCCCCCAHIIJACCCCCCCCCCCCC
CCCCCAKKKKKKKKKKKAKKKKKKKKKKKAKKKKKKKKKKKAKKKKKKKKKKKAKKKKKKKKKKKAHJACCCCCAHJACCCCCCCCCCCCCCCAHIIJACCCCCCCCCCCCC
CCCCCAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMAHJACCCCCAHJACCCCCCCCCCCCCCCAHIIJACCCCCCCCCCCCC
CCCCCAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMAHJACCCCCAHJACCCCCCCCCCCCCCCAHIIJACCCCCCCCCCCCC
CCCCCAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMAHJACCCCCAHJACCCCCCCCCCCCCCCAHIIJACCCCCCCCCCCCC
CCCCCAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMAHJJJJJJJJJJACCCCCCCCCCCCCCCAHIIJACCCCCCCCCCCCC
CCCCCAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLAHJACCCCCAHJACCCCCCCCCCCCCCCCAHIIJACCCCCCCCCCCCC
CCCCCAKMMMMMMMMMMAKMMMMMMMMMMAKMMMMMMMMMMAKMMMMMMMMMMAKMMMMMMMMMAHJACCCCCAHJACCCCCCCCCCCCCCCCAHIIJACCCCCCCCCCCCC
CCCCCCAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAHJAAAACAAHJAAAAAAACCCCCCCCCCAHIIJACCCCCCCCCCCCC
CCCCCCCCCCCAKKKKKKKKKKKAKKKKKKKKKKKAKKKKKKKKKKKAKKKKKKKKKKKAKKKKAHJAKKKAKAHJAKKKKKKACCCCCCCCCAHIIJACCCCCCCCCCCCC
CCCCCCCCCCCAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMAKLLLAHJJJJJJJJJJALLLLLMACCCCCCCCCAHIIJACCCCCCCCCCCCC
CCCCCCCCCCCAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMAKLLAHJALLLMAAHJALLLLLLMACCCCCCCCCAHIIJACCCCCCCCCCCCC
CCCCCCCCCCCAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMAKLLAHJALLLMAAHJALLLLLLMACCCCCCCCCAHIIJACCCCCCCCCCCCC
CCCCCCCCCCCAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMAKLLAHJALLLMAAHJALLLLLLMACCCCCCCCCAHIIJACCCCCCCCCCCCC
CCCCCCCCCCCAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMAKLLAHJALLLMAAHJALLLLLLMACCCCCCCCCAHIIJACCCCCCCCCCCCC
CCCCCCCCCCCAKMMMMMMMMMMAKMMMMMMMMMMAKMMMMMMMMMMAKMMMMMMMMMMAKMMAHJAMMMMAAHJAMMMMMMMACCCCCCCCCAHIIJACCCCCCCCCCCCC
CCCCCCAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAHJJJJJJJJJJAAAAAAAAAAAAAACCCCAHIIJACCCCCCCCCCCCC
CCCCCAKKKKKKKKKKKAKKKKKKKKKKKAKKKKKKKKKKKAKKKKKKKKKKKAKKKKKKKKAHJAKKKKKAHJAKKAKKKKKKKKKKKACCCAHIIJACCCCCCCCCCCCC
DCDCDAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLAHJAKLLLLAHJALMAKLLLLLLLLLMADCDAHIIJACDCDCDCDCDCDC
CCCCCAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLAHJAKLLLLAHJALMAKLLLLLLLLLMACCCAHIIJACCCCCCCCCCCCC
CCCCCAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLAHJAKLLLLAHJALMAKLLLLLLLLLMACCCAHIIJACCCCCCCCCCCCC
CCCCCAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLAHJJJJJJJJJJALMAKLLLLLLLLLMACCCAHIIJACCCCCCCCCCCCC
CCCCCAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLLLLMAKLLLLLLAHIJAKLLLAHJALLMAKLLLLLLLLLMACCCAHIIJACCCCCCCCCCCCC
CCCCCAKMMMMMMMMMMAKMMMMMMMMMMAKMMMMMMMMMMAKMMMMMMMMMMAKMMMMMMAHJAAKMMMAHJAMMMAKMMMMMMMMMMACCCAHIIJACCCCCCCCCCCCC
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAHJAAAAAAAHJAAAAAAAAAAAAAAAAAAAAAHJJJAAAAAAAAAAAAAA
EEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEAHJAEEEEEAHJAEEEEEEEEEEEEEEEEEEEEAAAAEEEEEEEEEEEEEE
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFAHJAFFFFFAHJAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFAHJAFFFFFAHAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFAAFFFFFFFAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGG
```

#### pic_remodel_table (48 x 28)

Legend: the picture palette (2.3).

```
CCCCCCCCCCCCCCCCCCCCCCCCCCCCAAAAAAAAAAAAAACCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCAHHHHHHHHHHHHHHACCCCC
CCAAAAACAAAAACCCCCCCCCCCCCCAHJJJJJAJJJJJJJACCCCC
CAKKKKKAKKKKKACCCCCCCCCCCCCCAAAAAAAAAAAAAAACCCCC
CAKLLLMAKLLLMACCCCCCCCCCCCCCCCHCCCACCCCAHJACCCCC
CAKMMMMAKMMMMACCCCCCCCCCCCCCCCHCCCACCCCAHJACCCCC
CCAAAAAAAAAAAAAACAAAAACCCCCCCCHCCCACCCCAHJACCCCC
CCCCAKKKKKAKKKKKAKKKKKACCCCCCCHCCHACCCCAHJACCCCC
CCCCAKLLLMAKLLLMAKLLLMACCCCCCHAAAAAACCCAHJACCCCC
CCCCAKMMMMAKMMMMAKMMMMACCCCCCAOOOOOOACCAHJACCCCC
CCAAAAAAAAAAAAAAAAAAAAAAACCCCAOHHHHIACCAHJACCCCC
CAKKKKKAKKKKKAKKKKKAKKKKKACCCAOHHHHIACCAHJACCCCC
CAKLLLMAKLLLMAKLLLMAKLLLMACCCAOIIIIIACCAHJACCCCC
CAKMMMMAKMMMMAKMMMMAKMMMMACCHJAAAAAACCCAHJACCCCC
CCAAAAAAAAAAAAAAAAAAAAAAAAAAHJJJJJCCCCCAHJACCCCC
CCCCAKKKKKAKKKKKAKKKKKAKKKKKHKKKHKACCCCAHJACCCCC
CCCCAKLLLMAKLLLMAKLLLMAKLLLMHKLLHMACCCCAHJACCCCC
CCCCAKMMMMAKMMMMAKMMMMAKMMMMHKMHJMACCCCAHJACCCCC
CCAAAAAAAAAAAAAAAAAAAAAAAAAHJJJJJAAAACCAHJACCCCC
CAKKKKKAKKKKKAKKKKKAKKKKKAKHKKKHKKKKKACAHJACCCCC
DAKLLLMAKLLLMAKLLLMAKLLLMAKHLLMHKLLLMADAHJACDCDC
CAKMMMMAKMMMMAKMMMMAKMMMMAKHJJJJKMMMMACAHJACCCCC
AAAAAAAAAAAAAAAAAAAAAAAAAAAHAAHJAAAAAAAAHJAAAAAA
EEEEEEEEEEEEEEEEEEEEEEEEEEHJEEHEEEEEEEEEAAEEEEEE
EFFFFFFFFFFFFFFFFFFFFFFFFFHFFFHFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGG
```

#### pic_market_zoom (112 x 72)

Legend: the picture palette (2.3).

```
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACCCCCCCCC
CCCCCCCABQQQQQQQQQQQQQQBBBBBBBBBBBBBQQQQQQQQQQQQQQBBBBBBBBBBBBBQQQQQQQQQQQQQQBBBBBBBBBBBBBQQQQQQQQQQQQQACCCCCCCC
CCCCCCCABSSSSSSSSSSSSSSBBBBBBBBBBBBBSSSSSSSSSSSSSSBBBBBBBBBBBBBSSSSSSSSSSSSSSBBBBBBBBBBBBBSSSSSSSSSSSSSACCCCCCCC
CCCCCCCABSSSSSSSSSSSSSSBBBBBBBBBBBBBSSSSSSSSSSSSSSBBBBBBBBBBBBBSSSSSSSSSSSSSSBBBBBBBBBBBBBSSSSSSSSSSSSSACCCCCCCC
CCCCCCCABSSSSSSSSSSSSSSBBBBBBBBBBBBBSSSSSSSSSSSSSSBBBBBBBBBBBBBSSSSSSSSSSSSSSBBBBBBBBBBBBBSSSSSSSSSSSSSACCCCCCCC
CCCCCCCABSSSSSSSSSSSSSSBBBBBBBBBBBBBSSSSSSSSSSSSSSBBBBBBBBBBBBBSSSSSSSSSSSSSSBBBBBBBBBBBBBSSSSSSSSSSSSSACCCCCCCC
CCCCCCCABSSSSSSSSSSSSSSBBBBBBBBBBBBBSSSSSSSSSSSSSSBBBBBBBBBBBBBSSSSSSSSSSSSSSBBBBBBBBBBBBBSSSSSSSSSSSSSACCCCCCCC
CCCCCCCABSSSSSSSSSSSSSSBBBBBBBBBBBBBSSSSSSSSSSSSSSBBBBBBBBBBBBBSSSSSSSSSSSSSSBBBBBBBBBBBBBSSSSSSSSSSSSSACCCCCCCC
CCCCCCCABSSSSSSSSSSSSSSBBBBBBBBBBBBBSSSSSSSSSSSSSSBBBBBBBBBBBBBSSSSSSSSSSSSSSBBBBBBBBBBBBBSSSSSSSSSSSSSACCCCCCCC
CCCCCCCABSSSSSSSSSSSSSSBBBBBBBBBBBBBSSSSSSSSSSSSSSBBBBBBBBBBBBBSSSSSSSSSSSSSSBBBBBBBBBBBBBSSSSSSSSSSSSSACCCCCCCC
CCCCCCCABSSSSSAAAASSSSSBBBBAAAABBBBBSSSSAAAAASSSSSBBBBAAAABBBBBSSSSAAAAASSSSSBBBBAAAABBBBBSSSSAAAASSSSSACCCCCCCC
CCCCCCCABSSAAASSSSAASSSBAAABBBBAAABBSSAASSSSSAASSSBAAABBBBAAABBSSAASSSSSAASSSBAAABBBBAAABBSSAASSSSAAASSACCCCCCCC
CCCCCCCABSASSSSSSSSSAASABBBBBBBBBBABSASSSSSSSSSASSABBBBBBBBBBABSASSSSSSSSSASSABBBBBBBBBBABAASSSSSSSSSASACCCCCCCC
CCCCCCCABASSSSSSSSSSSSABBBBBBBBBBBBAASSSSSSSSSSSAABBBBBBBBBBBBAASSSSSSSSSSSAABBBBBBBBBBBBASSSSSSSSSSSSAACCCCCCCC
CCCCCCCAASSSSSSSSSSSSTABBBBBBBBBBBBASSSSSSSSSSSSSABBBBBBBBBBBKASSSSSSSSSSSSABBBBBBBBBBBBKASSSSSSSSSSSSSACCCCCCCC
CCCCCCCCASSSSSSSSSSSSABBBBBBBBBBBBBASSSSSSSSSSSSABBBBBBBBBBBBBASSSSSSSSSSSSABBBBBBBBBBBBBASSSSSSSSSSSSTACCCCCCCC
CCCCCCCCASSSSSSSSSSSSTABBBBBBBBBBBBASSSSSSSSSSSSABBBBBBBBBBBBBASSSSSSSSSSSSABBBBBBBBBBBBKASSSSSSSSSSSSTACCCCCCCC
CCCCCCCCCASSSAAASSSSSTABBBBBBBBBBBKAASSSSSSSSSSSTABBBBBBBBBBBKASSSSSSSSSSSTAABBBBBBBBBBBKASSSSSSAAASSTACCCCCCCCC
CCCCCCCCCCASAHHHASSTTACABKBBBBBBKKACCASTSSSSSTTTACABKBBBBBBKKACASTTSSSSSTTACCABKBBBBBBKKACASTSSAHHHATACCCCCCCCCC
CCCCCCCCCCCAAHIJATTAACCCAABKKKKKAACCCCAASTTTTAAACCCAABKKKKKAACCCAAASTTTTAACCCCAABKKKKKAACCCAASTAHIJAACCCCCCCCCCC
CCCCCCCCCCCCAHIJAAACCCCCCCAAAAAACCCCCCCCAAAAACCCCCCCCAAAAAACCCCCCCCAAAAACCCCCCCCAAAAAACCCCCCCAAAHIJACCCCCCCCCCCC
CCCCCCCCCCCCAHIJACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIJACCCCCCCCCCCC
CCCCCCCCCCCCAHIJACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAAAAAAAHIJACCCCCCCCCCCC
CCCCCCCCCCCCAHIJACCCCCCCCAAAACCCCCAAAACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAANNNNNNAHIJACCCCCCCCCCCC
CCCCCCCCCCCCAHIJACCCCCCCAEEEEACCCAQQQQACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCANNOOOOOONAIJACCCCCCCCCCCC
CCCCCCCCCCCCAHIJACCCCCCAEFFFFEACAQSSSSQACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCANOOOOOOOONAJACCCCCCCCCCCC
CCCCCCCCCCCCAHIJACCCCCAEFFFFFFEAQSSSSSSQACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCANOOOOOOOOOPAJACCCCCCCCCCCC
CCCCCCCCCCCCAHIJACCCCCAEFFFFFFAQSSSSSSSTACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCANOOOOOOOOOONAACCCCCCCCCCCC
CCCCCCCCCCCCAHIJACCCCAEFFFFFFFAQSSSSSSSTACCCCCCCCCCCCCCCCCCCCCCCAAAAAAACCCCCCCCCCCCACANOOOOOOOOOOPAACCCCCCCCCCCC
CCCCCCCCCCCCAHIJACCCCAEFFFFFFFAQSSSSSSSTACCCCCCCCCCCCCCCCCCAAAAABBBBBBBAAAACCCCCCAABAANOOOOOOOOOOPAACCCCCCCCCCCC
CCCCCCCCCCCCAHIJACCCCAAEFFFFFFGAQSSSSSSTAACCCCCCCCCCCCCCCAABBBBBKKKKKKKBBBBAACCCABBLAANOOOOOOOOOOPAACCCCCCCCCCCC
CCCCCCCCCCCCAHIJACCAAQAEGFFFFGAAQTSSSSTAQQACCCCCCCCCCCCCABBKKKKKKKKKKKKKKKKBBACABKKLACANOOOOOOOOPAJACCCCCCCCCCCC
CCCCCCCCCCCCAHIJACAQQSSAAEGGGAOOAAQTTTASSSQACCCCCCCCCCCABKKAKKKKKKKKKKKKKKKKKAABKKKLACANOOOOOOOPAIJACCCCCCCCCCCC
CCCCCCCCCCCCAHIJACAQSSSSSAAAAOOOOOAAAASSSSSQACCCCCCCCCCABKKKKKKKKKKKKKKKKKKKABBKKKKLACCANPPOOPPAHIJACCCCCCCCCCCC
CCCCCCCCCCCCAHIJAAQSSSSSSSANOOOOOOOAQSSSSSSSQACCCCCCCCCABKKKKKKKKKKKKKKKKKKKKABLKKKLACCCAAANPAAAHIJACCCCCCCCCCCC
CCCCCCCCCCCCAHIJAAQSSSSSSSANOOOOOOOAQSSSSSSSTACCCCCCCCCCABLKKKKKKKKKKKKKKKKKLAAABKKLACCCCCCAACCAHIJACCCCCCCCCCCC
CCCCCCCCCCCCAHIJAAQSSSSSSSANOOOOOOOAQSSSSSSSTACCCCCCCCCCCAABLLKKKKKKKKKKLLLLACCCABKLACCCCCCCCCCAHIJACCCCCCCCCCCC
CCCCCCAAAAAAAAAAAAQSSSSSSSANOOOOOOOAQSSSSSSTAAAAAAAAAAAAAAAAAABLLLLLLLLLAAAAAAAAAABLAAAAAAAAAAAAAAAAAAAAACCCCCCC
CCCCCAHHHHHHHHHHHHAQSSSSSTAANOOOOOPAAQSSSSSTAHHHHHHHHHHHHHHHHHAAAAAAAAAAHHHHHHHHHHAAHHHHHHHHHHHHHHHHHHHHHACCCCCC
CCCCCAHIIIIIIIIIIIIAQTTTTAIIANPPPPAIIAQTTTTAIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIJACCCCCC
CCCCCAHIIIIIIIIIIIIIAAAAAIIIIAAAAAIIIIAAAAAIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIJACCCCCC
CCCCCAHIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJACCCCCC
CCCCCAHIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJACCCCCC
DCDCDAHIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJADCDCDC
CCCCCAHIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJACCCCCC
CCCCCAHIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJACCCCCC
CCCCCAHIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJACCCCCC
CCCCCAHIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJACCCCCC
CCCCCAHIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJACCCCCC
CCCCCAHIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJACCCCCC
CCCCCAHIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJACCCCCC
CCCCCAHIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJACCCCCC
AAAAAAHIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJIIIJAAAAAAA
KKKKKAHJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJAKKKKKK
KLLLLLAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAALLLLLLM
KLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLM
KLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLM
KLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLM
KLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLM
KLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLM
KLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLM
KLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLM
KLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLM
KLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLM
KLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLM
KMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMM
```

#### pic_market_table (48 x 28)

Legend: the picture palette (2.3).

```
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACCCC
CCABQQQQQQQQBBBBBBBBQQQQQQQQQBBBBBBBBQQQQQQQACCC
CCABSSSSSSSSBBBBBBBBSSSSSSSSSBBBBBBBBSSSSSSSACCC
CCABSSSSSSSSBBBBBBBBSSSSSSSSSBBBBBBBBSSSSSSSACCC
CCABSSSSSSSSBBBBBBBBSSSSSSSSSBBBBBBBBSSSSSSSACCC
CCABAAAAAAASBAAAAAABSAAAAAASSAAAAAABBAAAAAAAACCC
CCAASSSSSSSAABBBBBBAASSSSSSAABBBBBBAASSSSSSSACCC
CCCASAASSSSABBBBBBBASSSSSSSABBBBBBBASSSSSAATACCC
CCCCAHHATTTAABKKKKKAASTTTTTAABKKKKKAASTTAHHACCCC
CCCCAHJAAAAACAAAAAACCAAAAAACCAAAAAACCAAAAHJACCCC
CCCCAHJACCAEACAQACCCCCCCCCCCCCCCCCCCCANNNAJACCCC
CCCCAHJACAEFEAQSQACCCCCCCCCCCCCCCCCCANOOONAACCCC
CCCCAHJACAEFAQSSTACCCCCCCAAAAAAAACAAANOOOPAACCCC
CCCCAHJAAAEGGAQTTAACCCCCABBBBBBBBABBANOOOPAACCCC
CCCCAHJAQSAAAOAAASQACCCABAKKKKKKABLLAANPPAJACCCC
CCAAAAAAQSANOOAQSSTAAAAAABLLLLLLAAABAAAAAAAAACCC
CAHHHHHAQTTANPPAQTTAHHHHHAAAAAAAHHHAHHHHHHHHHACC
DAHIIIIIAAAIAAAIAAAIIIIIIIIIIIIIIIIIIIIIIIIIJADC
CAHIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIJACC
CAHIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIJACC
AAHIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIJAAA
KAHJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJAKK
KLAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAALLM
KLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLM
KLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLM
KLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLM
KMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMM
```

#### pic_councilroom_zoom (112 x 72)

Legend: the picture palette (2.3).

```
XJXJXJXJXJXJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJAAAAAAAAAAAAAAAAAAJXJXJXJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJAQQQQQQQQQQQQQQQQQQAJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJAQSSSSSSSSSSSSSSSSTAJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJAAAJJJJJJJJJJXJJJJJJJJJAQSSSSSSSSSSSSSSSSTAJJJJJJXJJJJJJJJJJJXJAAAJJJJJJJXJJJJJJJJJJJXXJX
XJJJJJJJJJJJXJJJJJJJAAACJCAAAJJJJJJJXJJJJJJJJJAQSSSSSSSSSSSSSSSSTAJJJJJJXJJJJJJJJJJAAACJCAAAJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJACCCCJCCCCAJJJJJJXJJJJJJJJJAQSSSSSSSSSSSSSSSSTAJJJJJJXJJJJJJJJJACCCCJCCCCAJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJACCCCCJCCCCCAJJJJJXJXJXJXJXJAQSSSSSSSSSSSSSSSSTAJJJJJJXJJJJJJJJACCCCCJCCCCCAJJXJXJXJXJXJXJXJJJ
XJJJJJJJJJJJXJJJJACCCCCCJCCCCCCAJJJJXJJJJJJJJJAQSSSSSAAAAAASSSSSTAJJJJJJXJJJJJJJACCCCCCJCCCCCCAJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJACCCCCCJCCCCCCCAJJJXJJJJJJJJJAQSSSSANNNNNNASSSSTAJJJJJJXJJJJJJACCCCCCCJCCCCCDAJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJACCCCCCCJCCCCCCDAXJXXJJJJJJJJJAQSSSSANOOOOPASSSSTAJJJJJJXJJJJJJACCCCCCCJCCCCCCCAXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJACCCCCCCJCCCCCCDAJJJXJJJJJJJJJAQSSSANOOOOOONASSSTAJJJJJJXJJJJJJACCCCCCCJCCCCCCDAXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJACCCCCCCCJCCCCCCDAJJJXJJJJJJJJJAQSSSANOOOOOOPASSSTAJJJJJJXJJJJJACCCCCCCCJCCCCCCDAXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJXACCCCCCCCJCCCCCCDAJJJXJJJJJJJJJAQSSSANOOOOOOPASSSTAJJJJJJXJXJXJACCCCCCCCJCCCCCCDAXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJACCCCCCCCJCCCCCCDAJJJXJJJJJJJJJAQSSSSANOOOOPASSSSTAJJJJJJXJJJJJACCCCCCCCJCCCCCCDAXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJACCCCCCCCJCCCCCCDAJJJXJJJJJJJJJAQSSSSANPPPPPASSSSTAJJJJJJXJJJJJACCCCCCCCJCCCCCCDAXJJJJJJJJJJJXJJJ
XXJXJXJXJXJXXJJACCCCCCCCJCCCCCCDAJJJXJJJJJJJJJAQSSSSSAAAAAASSSSSTAJXJXJXXJJJJJACCCCCCCCJCCCCCCDAXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJACCCCCCCCJCCCCCCDAJJJXJJJJJJJJJAQSSSSSSSSSSSSSSSSTAJJJJJJXJJJJJACCCCCCCCJCCCCCCDAXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJACCCCCCCCJCCCCCCDAJJJXJJJJJJJJJAQSSSSSSSSSSSSSSSSTAJJJJJJXJJJJJACCCCCCCCJCCCCCCDAXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJACCCCCCCCJCCCCCCDAJJJXJJJJJJJJJAQSSSSSSSSSSSSSSSSTAJJJJJJXJJJJJACCCCCCCCJCCCCCCDAXJJJJJJJJJJJXJXJ
XJJJJJJJJJJJXJJACCCCCCCCJCCCCCCDAJJJXJJJJJJJJJAQSSSSSSSSSSSSSSSSTAJJJJJJXJJJJJACCCCCCCCJCCCCCCDAXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJACCCCCCCCJCCCCCCDAJJJXJJJJJJJJJAQSSSSSSSSSSSSSSSSTAJJJJJJXJJJJJACCCCCCCCJCCCCCCDAXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJACCCCCCCCJCCCCCCDAJJJXXJXJXJXJXAQSSSSSSSSSSSSSSSSTAJJJJJJXJJJJJACCCCCCCCJCCCCCCDAXXJXJXJXJXJXXJJJ
XJJJJJJJJJJJXJJACCCCCCCCJCCCCCCDAJJJXJJJJJJJJJAQSSSSSSSTTSSSSSSSTAJJJJJJXJJJJJACCCCCCCCJCCCCCCDAXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJACCCCCCCCJCCCCCCDAJJJXJJJJJJJJJAQSSSSSTTAAQTSSSSSTAJJJJJJXJJJJJACCCCCCCCJCCCCCCDAXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJACCCCCCCCJCCCCCCDAJXJXJJJJJJJJJAQSSSTTAAJJAAQTSSSTAJJJJJJXJJJJJACCCCCCCCJCCCCCCDAXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJACCCCCCCCJCCCCCCDAJJJXJJJJJJJJJAQSTTAAJJJJJJAAQTSTAJJJJJJXJJJJJACCCCCCCCJCCCCCCDAXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJACCCCCCCCJCCCCCCDAJJJXJJJJJJJJJAQTAAJJJJJJJJJXAAQTAJJJJJJXJJJJJACCCCCCCCJCCCCCCDAXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXXJACCCCCCCCJCCCCCCDAJJJXJJJJJJJJJJAAJJJJJJJJJJJXJJAAJJJJJJJXXJXJXACCCCCCCCJCCCCCCDAXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJACCCCCCCCJCCCCCCDAJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJACCCCCCCCJCCCCCCDAXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJACCCAAAAAACCCCCCDAJJJXJJJJAAAAAAJXJJJJJJJJJJJXJJJAAAAAAJJXJJJJJACCCCCCCAAAAAACCDAXJJJJJJJJJJJXJJJ
XJXJXJXJXJXJXJJACCAIIIIIIACCCCCDAJJJXJJJAIIIIIIAXJJJJJJJJJJJXJXAIIIIIIAJXJJJJJACCCCCCAIIIIIIACDAXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJACCAIJJJJXACCCCCDAJJJXJJJAIJJJJXAXJJJJJJJJJJJXJJAIJJJJXAJXJJJJJACCCCCCAIJJJJXACDAXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJACCAIJJJJXACCCCCDAJJJXJJJAIJJJJXAXJJJJJJJJJJJXJJAIJJJJXAJXJJJJJACCCCCCAIJJJJXACDAXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJACCAIJJJJXACCCCCDAJJJXJJJAIJJJJXAXXJXJXJXJXJXXJJAIJJJJXAJXJJJJJACCCCCCAIJJJJXACDAXJJJJJJJJJJJXXJX
XJJJJJJJJJJJXJJACCAIJJJJXACCCCCDAJJJXJJJANJJJJXAXJJJJJJJJJJJXJJAIJJJJXAJNJJJJJACCCCCCAIJJJJXACDAXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJACDAIJJJJXADDDDDDAJJJXJJJAIJJJJXAXJJJJJJJJJJJXJJAIJJJJXAJXJJJJJACDDDDDAIJJJJXADDAXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJAAAIJJJJXAAAAAAAJJJJXJXJAOAJJJXAXJJJJJJJJJJJXJJAIJJJJXAAOAJJJJJAAAAAAAIJJJJXAAAJXJXJXJXJXJXJXJJJ
XJJJJJJJJJJJXJJJJJAIJJJJXAJJJJJJJJJJXJJABBBAJJXAAAAAAAAAAAAAAAAAIJJJJXABBBAJJJJJJJJJXAIJJJJXAJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJAIJJJJXAJJJJJJJAAAAAAABBKAHHHHHHHHHHHHHHHHHHHHHHHHHXABBKAAAAAJJJJJXAIJJJJXAJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJAIJJJJXAAAAAAHHHHHHHHABBKAHHHHHHHHHHHHHHHHHHHHHHHHHHABBKAHHHHHHAAAAAIJJJJXAXJXXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJAIJJJJHHHHHHHHHHHHHHHABBKAHHHHHHHHHHHHHHHHHHHHHHHHHHABBKAHHHHHHHHHHHHHJJJXAJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJAHHHHHHHHHHHHHHHHHHHHABBKAHHHHHHHHHHHHHHHHHHHHHHHHHHABBKAHHHHHHHHHHHHHHHHHHAJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJXJHHHHHHHHHHHHHHHHHHHHHHHABBKAHHHHHAAAAAAAAHHHHHHHHHHHHHABBKAHHHHHHHHHHHHHHHHHHHHHXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJHHHHHHHHHHHHHHHHHHHHHHHHHABKKAHHHHABBBBBBBBAHHHHHHHHHHHHABKKAHHHHHHHHHHHHHHHHHHHHHHHJJJJJJJJJJXJJJ
XJJJJJJJJJJJHHHHHHHHHHHHHHHHHHHHHHHHHHHHAAAHHHHHABBBBBBBKAHHHHHHHHHHHHHAAAHHHHHHHHHHHHHHHHHHHHHHHHHHJJJJJJJJXJJJ
XXJXJXJXJXJHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHABBBBBBBKAHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHJJJJJJJXJJJ
XJJJJJJJJJAHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHABKKKKKKKAHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHIAJJJJJJXJJJ
XJJJJJJJJJAHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHAAAAAAAAHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHIJAJJJJJJXJJJ
XJJJJJJJJJAHIHIIHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHIIIIJAJJJJJJXJXJ
XJJJJJJJJJJAHJIIHIIHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHIIIIIJJAJJJJJJJXJJJ
XJJJJJJJJJJJAAHIIIIHIIIHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHIIIIIIIIJAAJJJJJJJJXJJJ
XJJJJJJJJJJJXJAHJJIIIIIHIIIIIIHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHIIIIIIIIIIIIJJJAJXJXJXJXJXXJJJ
XJJJJJJJJJJJXJJAAAHJJJIIIIIIIIHIIIIIIIIIHHHHHHHHHHHAAAAAAAAAHHHHHHHHHHHHIIIIIIIIIIIIIIIIIIJJJJAAAJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJAAAAHJJJIIIIIIIIIIIIIIHIIIIIIIIIAIIIIIIIIIAIIIIIIIIIIIIIIIIIIIIIIIIIJJJJAAAAJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJAAAAHJJJJJJIIIIIIIIIIIIIIIIIAIJJJJJJJXAIIIIIIIIIIIIIIIIIIJJJJJJJAAAAXJXJXJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJAAAAAAAHJJJJJJJJJIIIIIIIAIJJJJJJJXAIIIIIIIIJJJJJJJJJJAAAAAAAJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJAAAAAAAAAAHJJJJJJAIJJJJJJJXAJJJJJJJJAAAAAAAAAAJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXXJXJXJXJXJXXJJJJJJJJJJJXJJJJJJAAAAAAAAIJJJJJJJXAAAAAAAAAJJJXXJXJXJXJXJXXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJAIJJJJJJJXAJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJAIJJJJJJJXAJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJXJXJXJXJXJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJAIJJJJJJJXAJXJXJXJXJXJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJAIJJJJJJJXAJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJAIJJJJJJJXAJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXXAIJJJJJJJXAJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXXJX
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJAIJJJJJJJXAJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJAIJJJJJJJXAJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJXJXJXJXJXJXJAIJJJJJJJXAJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJXJXJXJXJXJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJAIJJJJJJJXAJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJAIJJJJJJJXAJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXXJXJXJXJXJXXJJJJJJJJJJJXJAIJJJJJJJXAJJJJJJJJJJJXJJJJJJJJJJJXXJXJXJXJXJXXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJAIJJJJJJJXAJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJAIXXXXXXXXAJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
```

#### pic_councilroom_table (48 x 28)

Legend: the picture palette (2.3).

```
XJJJJJJJXJJJJJJJXJJJAAAAAAAAJJJJXJJJJJJJXJJJJJJJ
XJJJJJJJAAJAAJJJXJJAQQQQQQQQAJJJXJJAAJAAXJJJJJJJ
XJJJJJJACCJCCAJJXJJAQSSAASSTAJJJXJACCJCCAJJJJJJJ
XJJJJJACCCJCCCAJXJJAQSANNASTAJJJXACCCJCCCAJJJJJJ
XJJJJJACCCJCCDAJXJJAQSANPASTAJJJXACCCJCCDAJJJJJJ
XJJJJJACCCJCCDAJXJJAQSANPASTAJJJXACCCJCCDAJJJJJJ
XJJJJJACCCJCDAJJXJJAQSSAASSTAJJJXACCCJCDAJJJJJJJ
XJJJJJACCCJCDAJJXJJAQSSSSSSTAJJJXACCCJCDAJJJJJJJ
XJJJJJACCCJCDAJJXJJAQSSTTSSTAJJJXACCCJCDAJJJJJJJ
XJJJJJACCCJCDAJJXJJAQTTAAQTTAJJJXACCCJCDAJJJJJJJ
XJJJJJACAAACDAJJXAAAAAAJXAAAAAJJXACCAAADAJJJJJJJ
XJJJJJAAIIIADAJJAIIIAJJJXJAIIIAJXACAIIIAAJJJJJJJ
XJJJJJAAIJXADAJJAIJXAJJJXJAIJXAJXACAIJXAAJJJJJJJ
XJJJJJAAIJXADAJJAIJXAJJJXJAIJXAJXACAIJXAAJJJJJJJ
XJJJJJJAIJXAAAAAAOJXAAAAAAAIJXOAAAAAIJXAXJJJJJJJ
XJJJJJJAIJXAHHHHHBHHHHHHHHHHHHBHHHHHIJXAXJJJJJJJ
XJJJJJAHHHHHHHHHHBHHHHHHHHHHHHBHHHHHHHHHHAJJJJJJ
XJJJJHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHJJJJJ
XJJJAHIIHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHIIIAJJJJ
XJJJJAHJHIIIIIHHHHHHHHAAAHHHHHHHHHIIIIIIJJAJJJJJ
XJJJJJAAHJJJJIHIIIIIIAIIIAIIIIIIIIIJJJJJAAJJJJJJ
XJJJJJJJAAAAAHJJJJJJJAIJXAJJJJJJJJJAAAAAXJJJJJJJ
XJJJJJJJXJJJJAAAAAAAAAIJXAAAAAAAAAAJJJJJXJJJJJJJ
XJJJJJJJXJJJJJJJXJJJJAIJXAJJJJJJXJJJJJJJXJJJJJJJ
XJJJJJJJXJJJJJJJXJJJJAIJXAJJJJJJXJJJJJJJXJJJJJJJ
XJJJJJJJXJJJJJJJXJJJJAIJXAJJJJJJXJJJJJJJXJJJJJJJ
XJJJJJJJXJJJJJJJXJJJJAIJXAJJJJJJXJJJJJJJXJJJJJJJ
XJJJJJJJXJJJJJJJXJJJJAIXXAJJJJJJXJJJJJJJXJJJJJJJ
```

#### pic_gardens_zoom (112 x 72)

Legend: the picture palette (2.3).

```
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAAAACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAAHHHHAACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAAHHIIIIHHAACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHHIIIIJIIIHHACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIIIIIJIIIIIHACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIIIIIJIIIIIJACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIIIIIIJIIIIIIHACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAHIIIIIIIJIIIIIIJACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAHIIIIIIIJIIIIIIJAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
KKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKAHIIIIIIIJIIIIIIJAKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKK
KLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLAHIIIIIIIJIIIIIIJALLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLM
KLLLMLLLLLLLLLLLMLLLLLLLLLLLMLLLLLLLLLLLMLLLLLLAHIIIIIIIJIIIIIJAMLLLLLLLLLLLMLLLLLLLLLLLMLLLLLLLLLLLMLLLLLLLLLLM
KLLLMLLLLLLLLLLLMLLLLLLLLLLLMLLLLLLLLLLLMLLLLLLAHIIIIIIIJIIIIIJAMLLLLLLLLLLLMLLLLLLLLLLLMLLLLLLLLLLLMLLLLLLLLLLM
KLLLMLLLLLLLLLLLMLLLLLLLLLLLMLLLLLLLLLLLMLLLLLLAHIIIIIIIJIIIIIJAMLLLLLLLLLLLMLLLLLLLLLLLMLLLLLLLLLLLMLLLLLLLLLLM
KLLLMLLLLLLLLLLLMLLLLLLLLLLLMLLLLLLLLLLLMLLLLLLAHIIIIIIIJIIIIIJAMLLLLLLLLLLLMLLLLLLLLLLLMLLLLLLLLLLLMLLLLLLLLLLM
KLLLMLLLLLLLLLLLMLLLLLLLLLLLMLLLLLLLLLLLMLLLLLLAHIIIIIIIJIIIIIJAMLLLLLLLLLLLMLLLLLLLLLLLMLLLLLLLLLLLMLLLLLLLLLLM
KLLLMLLLLLLLLLLLMLLLLLLLLLLLMLLLLLLLLLLLMLLLLLLAHIIIIIIIJIIIIIJAMLLLLLLLLLLLMLLLLLLLLLLLMLLLLLLLLLLLMLLLLLLLLLLM
KLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLAHIIIIIIIJIIIIIJALLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLM
KLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLAHIIIIIIIJIIIIIJALLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLM
KLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLAHIIIIIIIJIIIIIJALLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLM
KLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLAHIIIIIIIJIIIIIJALLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLM
KLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLAHIIIIIIIJIIIIIJALLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLM
KLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLAHIIIIIIIJIIIIIJALLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLM
KLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLAHIIIIIIIJIIIIIJALLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLM
KMMMMAAAAAMMMMMMMAAAAMMMMMMMAAAAAMMMMMMMMMMMMMMAHJJJJJJJJJJJJJJAMMMMMMMMMMMMMMMAAAAAMMMMMMMAAAAMMMMMMMAAAAAMMMMM
NNNNAEEEEQQNNNNNAEEEEAANNNNAEEEEEANNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNNAEEEEEANNNNAAEEEEANNNNNAEEEEEANNNN
NOOAEFFFQSSQOOOAEFFFFEEAOOAEFFFFFEAOOOOOOOOOOOOOOOOOOOOOUOOOOOOOOOOOOOOOOOOOOAEFFFFFEQQOAEEFFFFEAOOOAEFFFFFEAOOP
NOOAEFFFQSSTAOAEFFFFFFGNNAEFFFFFFGAOOOOOOOOOOOOOOOOOOOOOVOOOOOOOOOOOOOOOOOOOOAEFFFFFQSSQAEFFFFFFEAOAEFFFFFFGAOOP
NOAEFFFFFQTGAAAEFFFFFFNNNNEFFFFFFFEAOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOAEFFFFFFQSSTAEFFFFFFGAANNFFFFFFFEAOP
NAAEFFFFFFFGAEAEFFFFFFNNNOEFFFFFFFGAAOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOAAEFFFFFFFQTAEFFFFFFFGANNNNFFFFFFGAAP
NAEAEFFFFFFGAFAEFFFFFFGNOAEFFFFFFFGAAOOOOOOOOOOOOOUOOOOOOOOOOUOOOOOOOOOOOOOAAEFFFFFFFGAFAEFFFFFFGANNNOFFFFFGAGAP
NAEAEFFFFFFGAFAEFFFFFFGAFAEFFFFFFGAGAOOOOOOOOOOOOOVOOOOOOOOOOVOOOOOOOOOOOOOAEAEFFFFFFGAFAEFFFFFFGAFNOFFFFFFGAGAP
NAEFAEFFFGGAFFFAEFFFFGAFFFAEGFFFGAFGAOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOAEFAEFFFGGAFFFAEFFFFGAFFFAEGFFFGAFGAP
NAEFFAEGGAAFFFFFAEGGGAFFFFFAAEGGAFFGAOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOAEFFAEGGAAFFFFFAEGGGAFFFFFAAEGGAFFGAP
NAEFFFAAAFFFFFFFFAAAAFFFFFFFFAAAFFFGAOOOOOOOOOOOOOOOOAAAAAOOOOOOOOOOOOOOOOOAEFFFAAAFFFFFFFFAAAAFFFFFFFFAAAFFFGAP
NAEFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFGAOOOOOOOOOOOOOOOAKKKKKAOOOOOOOOOOOOOOOOAEFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFGAP
NAEFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFGAOOOOOOOOOOOOOOOAKLLLMAOOOOOOOOOOOOOOOOAEFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFGAP
NAEFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFGAOOOOOOOOOOUOOOOAKLLLMAOOOOOUOOOOOOOOOOAEFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFGAP
NAEGAAAGGGGGGGGAAAGGGGGGGGAAAAGGGGGGAOOOOOOOOOOVOOOOAKLLLMAOOOOOVOOOOOOOOOOAEGGGAAAGGGGGGGGAAAGGGGGGGGGAAAGGGGAP
NOAAEEEAAAAAAAAEEEAAAAAAAAEEEEAAAAAAOOOOOOOOOOOOOOOOAKLLLMAOOOOOOOOOOOOOOOOOAAAAEEEAAAAAAAAEEEAAAAAAAAAEEEAAAAOP
NAEEFFFEEAOOONNFFFEEAOOOAEFFFFEAOOOOOOOOOOOOOOOOOOOOAKLLLMAOOOOOOOOOOOOOOOOOOOAEFFFEEAOOOAEFFFEEAOOOAEEFFFEAOOOP
NAEFFFFFGAOONNNNFFFFEAOAEFFFFFFEAOOOOOOOOOOOOOOOAAAAAKLLLMAAAAAAOOOOOOOOOOOOOAEFFFFFFEAOAEFFFFFQQAOAEFFFFFFEAOOP
AEFFFFFFFEAANNNOFFFFGAAAEFFFFFFGAAOOOOOOOOOOOAAAKKKKAKLLLMAKKKKKAAAOOOOOOOOOAEFFFFFFFGAAAEFFFFQSSQAAEFFFFFFGAAOP
AEFFFFFFFGAAENOFFFFFGAEAEFFFFFFGAEAOOOOOOOOAAKKKLLLLAKLLLMALLLLLKKKAAOOOOOOAAEFFFFFFFGAAEFFFFFQSSTEAEFFFFFFFEAAP
AEFFFFFFFGAAEFFFFFFFGAFAEFFFFFFGAGAOOOOOOOAKKLLLLVVVAKLLLMAVVVVLLLLKKAOOOOOAAEFFFFFFFGAFAEFFFFFQTAFAEFFFFFFFGAAP
AEFFFFFFFGAFAEFFFFFFGAFAEFFFFFFGAGAOOOOOOAKLLLVVVVVVAKMMMMAVVVVVVVLLLKAOOOOAEAEFFFFFFGAFAEFFFFFFGAFAEFFFFFFGAGAP
EAEFFFFFGAFFAEFFFFFGAFFAEGFFFFGGAGAOOOOOAKLLLVVVVVVVVAAAAAVVVVVVVVVLLLKAOOOAEAEFFFFFGAFFAEGFFFFGAFFFAEFFFFFGAGAP
EFAEGGGGAFFFFAEGGGGAFFFFAAEGGGAAFGAOOOOAKLLLLVVVVVVVVVVVVVVVVVVVVVVLLLLKAOOAEFAEGGGGAFFFFAAEGGGAFFFFFAEGGGGAFGAP
EFFAAAAAFFFFFFAAAAAFFFFFFFAAAAFFFGAOOOOAKLLLLVVVVVVVVVVVVVVVVVVVVVVLLLLMAOOAEFFAAAAAFFFFFFFAAAAFFFFFFFAAAAAFFGAP
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFGAOOOOOAKLLLLLVVVVVVVVVVVVVVVVVVLLLLLMAOOOAEFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFGAP
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFGAOOOOOAKMLLLLLLLLVVVVVVVVVVLLLLLLLLMMAOOOAEFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFGAP
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFGAOOOOOOAAKMLLLLLLLLLLLLLLLLLLLLLLMMAAOOOOAEFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFGAP
EGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGAOOOOOOOOAAKMMLLLLLLLLLLLLLLLLMMMAAOOOOOOAEGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGAP
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAOOOOOOOOOOOAAAKMMMMMMLLMMMMMMMAAAOOOOOOOOOAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAOP
NOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOAAAAAAAKMAAAAAAAOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOP
NOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOAAOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOP
NOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOP
NOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOP
NOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOP
NOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOP
NPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPP
```

#### pic_gardens_table (48 x 28)

Legend: the picture palette (2.3).

```
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCAAAACCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCAHHHHACCCCCCCCCCCCCCCCCCCCC
AAAAAAAAAAAAAAAAAAAAAHIIJIHAAAAAAAAAAAAAAAAAAAAA
KKKKKKKKKKKKKKKKKKKAHIIIJIJAKKKKKKKKKKKKKKKKKKKK
KLLLLLLLLLLLLLLLLLLAHIIIJIJALLLLLLLLLLLLLLLLLLLM
KLLLLLLLLLLLLLLLLLLAHIIIJIJALLLLLLLLLLLLLLLLLLLM
KLLLLLLLLLLLLLLLLLLAHIIIJIJALLLLLLLLLLLLLLLLLLLM
KLLLLLLLLLLLLLLLLLLAHIIIJIJALLLLLLLLLLLLLLLLLLLM
KLLLLLLLLLLLLLLLLLLAHIIIJIJALLLLLLLLLLLLLLLLLLLM
KMAAAMMAAAMAAAMMMMMAHJJJJJJAMMMMMMAAAMAAAMMAAAMM
AAEEEAAEEEAEEEANNNNNNNNNUNNNNNNNAAEEEAEEEAAEEEAN
AEFFGAEFFGAEFFEAOOOOOOOOOOOOOOOAAEFFGAEFFEAEFFEA
EAEFGAEGFGAEFFGAOOOOOUOOOOUOOOOAAEFFGAEFGGAEFGAA
EFAEAFAAEAFAEGAAOOOOOOOKOOOOOOOAEAEGAFAEAAFAEAGA
EGAAGGAAAGGAAAGAOOOOOOOKOOOOOOOAEGAAGGGAAGGGAGGA
AAEAAAEEAAAEEAAOOOOOUOOKAOOUOOOOAAEEAAAEEAAAEAAP
AEFEAEFFEAEFFEAOOOOAAAAKKAAAAOOOAEFFEAEFFEAEFEAP
EFFGAEFFGAEFFGAOOAAKKVVKVVVKKAAAAEFFGAEFFGAEFFEA
AEGGAAEGGAAEGAAOAKKVVVVVVVVVVKKAEAEGGAEGGAAEGGAA
EAAAFFAAAFFAAGAOAKMLVVVVVVVVLMMAEFAAAFAAAFFAAAGA
EGGGGGGGGGGGGGAOOAAKMMMMMMMMMAAAEGGGGGGGGGGGGGGA
AAAAAAAAAAAAAAOOOOOAAAAAAAAAAOOOAAAAAAAAAAAAAAAP
NOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOP
NPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPP
```

#### pic_feast_zoom (112 x 72)

Legend: the picture palette (2.3).

```
XJXJXJXJXJXJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJXJXJXJXJXJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXXJXJXJXJXJXXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXXJX
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJXJXJXJXJXJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJXJXJXJXJXJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXXJXJXJXJXJXXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXXJXJXJXJXJXXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJXJXJXJXJXJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJXJXJXJXJXJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXNNJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XXJXJXJXJXJXNNOJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXXJXJXJXJXJXXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJNNNNJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJNNNOJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJNNOJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJXJXJXJXJXJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJXJ
XJJJJJJJJJJJXNOJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJAAAAJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXXJXJXJXJXJXXJJJJJJJJJJJXJJJJJJJJJJJXABBBBAJJJJJXJJJJJJJJJJJXXJXJXJXJXJXXJJJ
XJJJJJJJJJJAAAAAAJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJABBBBBBAJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJABBBBBBAJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJABBBBBBBAJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJABBBBBKAJJJJJJXJXJXJXJXJXJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJABBBBBBKAJJJXJXJXJXJXJXJXJJJJJJJJJJJXJJJ
XJJJJJJJJJABBBBBKAJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJAABBBBBBKAJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJABBBBBKAJJJJJJXJJJJJJJJJJJXJJJJJJJJJJAAAAAAJJJJJJJXJJJJJJJJJABABBBBBKAJJJJXAAAAAAAAAAAAAAAAJJJJJJJXJJJ
XJJJJJJJJJABBBBBKAJXJXJXXJJJJJJJJJJJXJJJJJAAAAAHHHHHHAAAAAAJXJJJJJJJJABBBABKKKAXJXJXANNNNNNNNNNNNNNNNAJJJJJJXJJJ
XJJJJJJJJJABBBBBKAJJJJJJXJJJJJJJJJJJXJJAAAHHHHHRRRRRRHHHHHHAAJJJJJJJABBBBBAAAAJJJJJJXANOOOOOOOOOOOOPAJJJJJJJXJJJ
XJJJJJJJJJABBBBBKAJJJJJJXJJJJJJJJJJJXAAHHHRRRRRRRRRRRRRRRRRHHAAAJJJABBBBBBKAJJJJJJJJXANOOOOOOOOOOOOPAJJJJJJJXJJJ
XJXJXJXJXJABBBBBKAJJJJJJXJJJJJJJJJJJAHHRRRRRRRRRRRRRRRRRRRRRRHHHAJABBBBBBKAJJJJJJJJJXANOOOOOOOOOOOOPAJJJJJJJXJJJ
XJJJJJJJJJABBBBBKAJJJJJJXJJJJJJJJJAAHRRRRRRRRRRRRRRRRRRRRRRRRRRRHABBBBBBKAJJJJJJJJJJXJANOOOOOOOOOOPAJJJJJJJJXJJJ
XJJJJJJJJJABBBBBKAJJJJJJXJJJJJJJJAHHRRRRRRRRRRRRRRRRRRRRRRRRRRRRABBBBBBKAJJJJJJJJJJJXJANOOOOOOOOOOPAJJJJJJJJXJJJ
XJJJJJJJJJABBBBBKAJJJJJJXJJJJJJJAHRRRRRRRRRRRRRRRRRRRRRRRRRRRRRABBBBBBKAXJJJJJJJJJJJXJANOOOOOOOOOOPAJJJJJJJJXXJX
XJJJJJJJJJABBBBBKAJJJJJJXJJJJJJAHRRRRRRRRRRRRRRRRRRRRRRRRRRRRRABBBBBBKAJXJJJJJJJJJJJXJJANOOOOOOOOPAJJJJJJJJJXJJJ
XJJJJJJJJJABBBBBKAJJJJJJXJJJJJJAHRRRRRRRRRRRRRRRRRRRRRRRRRRRRRABBBBBKAJJXJJJJJJJJJJJXJJANOOOOOOOOPAJJJJJJJJJXJJJ
XJJJJJJJJJABBBBBKAJJJJJJXJJJJJAHRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRABBBBKAHAJXJJJJJJJJJJJXJJANOOOOOOOPAXJXJXJXJXJXJJJ
XJJJJJJJJJABBBBBKAJJJJJJXJJJJJAHRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRABKKKARJAJXJJJJJJJJJJJXJJJANOOOOOOPAJJJJJJJJJJXJJJ
XJJJJJJJJJABBBBBKAJJJJJJXJJJJAHRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRAAAARRJAJXJJJJJJJJJJJXJJJANOAAAAOPAJJJJJJJJJJXJJJ
XJJJJJJJJJABBBBBKAJJJJJJXXJXJAHRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRHAXJJJJJJJJJJJXXJXJAANNNNAAJJJJJJJJJJJXJJJ
XJJJJJJJJJABBBBBKAJJJJJJXJJJJAHRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRJAXJJJJJJJJJJJXJJJJJANOOPAXJJJJJJJJJJJXJJJ
XJJJJJJJJJABBBBBKAJJJJJJXJJJJAHRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRJAJXJJJJJJJJJJJXJJJJJANOOPAXJJJJJJJJJJJXJJJ
XJJJJJJJJJABBBBBKAXJXJXJXJJJJJAHRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRJAJXJXJXJXJXJXJXJJJJJANOOPAXJJJJJJJJJJJXJJJ
XJJJJJJJJJABBBBBKAJJJJJJXJJJJJAHRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRRJAJXJJJJJJJJJJJXJJJJJANOOPAXJJJJJJJJJJJXJJJ
XJJJJJJJJJABBBBBKAJJJJJJXJJJJJAJRRRRJRRRRJRRRRJRRRRJRRRRJRRRRJRRRRJRJAJJXJJJJJJJJJJJXJJJJJANOOPAXJJJJJJJJJJJXJJJ
XXJXJXJXJXABBBBBKAJJJJJJXJJJAAAAHRRJRRRRJRRRRJRRRRJRRRRJRRRRJRRRRJRRJAAAAAAJJJJJJJJJXJJJJJANOOPAXJJJJJJJJJJJXJJJ
XJJJJJJJJJABBBBBKAJJJAAAXAAAABBAAAJRRRRJRRRRJRRRRJRRRRJRRRRJRRRRJRRJAKBBBBBAAAJJJJJJXJJJJJANOOPAXJJJJJJJJJJJXJJJ
XJJJJJJJJJAAAAAAAAJJAUUUAAUUUAAUUUARRRJRRRRJRRRRJRRRRJRRRRJRRRRJRRJAKKKKKKKBBBAAJJJJXJJJJJANOOPAXJJJJJJJJJJJXJJJ
XJJJJJJJAAANNNNNNAAAUVVVAUVVVAUVVVUARJRRRRJRRRRJRRRRJRRRRJRRRRJRRJAKKKKKKKKKKKBBAJJJXJJJAAAAAAAAAAJJJJJJJJJJXJXJ
AAAAAAAANNNOOOOOONAUVVVAUVVVAUVVVVWAJJRRRJRRRRJRRRRJRRRRJRRRRJRJJAKKKKKKKKKKKKKKBAAAAAAANNNNNNNNNNAAAAAAAAAAAAAA
BBBBBBANOOOOOOOOOOAUVVVAAAAVAAAVVVWAAAHJJRRRRJRRRRJRRRRJRRRRJJJAAKKKKKKKKKKKKKKKKBABBANNOOOOOOOOOONABBBBBBBBBBBB
BBBBBANOOOOOOOOOOOAUVVAUUUUAUUUAVVWAKKAAHJJJJRRRRJRRRRJRRJJJJAAKKKKKKKKKKKKKKKKKKKBABANOOOOOOOOOOOONABBBBBBBBBBB
BBBBBANOOOOOOOOOOOOAUAUVVVAUVVVUAWWAKKKKAAAAHJJJJJJJJJJJJAAAAKKKKKKKKKKKKKKKKKKKKKLABBANPPPOOOOPPPPABBBBBBBBBBBB
QSSSSSANPOOOOOOOOOOOAAUVVVAUVVVVUAAKKKKKKKKKAAAAAAAAAAAAAKKKKKKKKKKKKKKKKKKKKKKKKLASSSSAAAANPPPAAAASSSSSSSSSSSST
QSSSSSSAANPPPPPPPPPPAAUVVAAAAVVVWAKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKLLASSSSSSSSSAAAASSSSSSSSSSSSSSSST
QSSSSSSSSAAAAAAAAAAASAUVAUUUUAVVWAKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKLLAASSSSSSSSSSSSSSSSSSSSSSSSSSSSSST
QSSSSSSSSSSSSSSSSSSSSSAUAUVVVUAWAKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKLLLLAASSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSST
QSSSSSSSSSSSSSSSSSSSSSSAUVVVVWAALLLKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKKLLLLLAAAASSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSST
QSSSSSSSSSSSSSSSSSSSSSSAUVVVVWAAAAABLLLLLLLLKKKKKKKKKKKKKKKLLLLLLLLLAAAAASSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSST
QSSSSSSSSSSSSSSSSSSSSSSAUVVVVWASSSSAAAAAAAAABLLLLLLLLLLLLLLAAAAAAAAASSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSST
QSSSSSSSSSSSSSSSSSSSSSSSAUWWWASSSSSSSSSSSSSSAAAAAAAAAAAAAAASSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSST
QSSSSSSSSSSSSSSSSSSSSSSSSAAAASSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSST
QSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSST
QSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSST
QSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSST
QSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSST
QSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSST
QSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSST
QSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSST
QSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSST
QSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSST
QTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT
```

#### pic_feast_table (48 x 28)

Legend: the picture palette (2.3).

```
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
JJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJ
JJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJ
JJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJ
JJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJ
JJJJJNJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJ
JJJJAOAJJJJJJJJJJJJJJJJJJJJJJJJJAAJJJJJJJJJJJJJJ
JJJABBBAJJJJJJJJJJJJJJJJJJJJJJJABBAJJJJJJJJJJJJJ
JJJABBKAJJJJJJJJJJJJJJJJJJJJJJABBKAJJJJJJJJJJJJJ
JJJABBKAJJJJJJJJJAAAAAAAAAJJJABABKAJJAAAAAAJJJJJ
JJJABBKAJJJJJJJAAHHHHHHHHHAAABBKAAJJANNNNNNAJJJJ
JJJABBKAJJJJJJAHHRRRRRRRRRHABBKAJJJJANOOOPAJJJJJ
JJJABBKAJJJJJAHRRRRRRRRRRRABBKAJJJJJJANOOPAJJJJJ
JJJABBKAJJJJAHRRRRRRRRRRRRABKAAJJJJJJANPPPAJJJJJ
JJJABBKAJJJJAHRRRRRRRRRRRRRAAJAJJJJJJJANNAJJJJJJ
JJJABBKAJJJJAHRRRRRRRRRRRRRRRJAJJJJJJJJNPJJJJJJJ
JJJABBKAJJJAAAHRRRRRRRRRRRRRRJAAAJJJJJJNPJJJJJJJ
AAAAAAAAAUUUUUUJRRRRRRRRRRRJJABBBAAAAAAAAAAAAAAA
BBANNNNNUVUVWUVUHJJRRRRRJJJAAKKKKBBAANNNNNABBBBB
QANPPOOPUWUUUUWKAAAHJJJJAAAKKKKKKKLASANPPPASSSST
QSAAANPAAUVWUVUKKKKAAAAAKKKKKKKLLLASSSAAAASSSSST
QSSSSAASSSUUUWLLLLLLLLLLLLLLLLLAAASSSSSSSSSSSSST
QSSSSSSSSSUVWAAAAAAAAAAAAAAAAAASSSSSSSSSSSSSSSST
QSSSSSSSSSSUWSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSST
QSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSST
QSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSST
QTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTT
```

#### pic_throneroom_zoom (112 x 72)

Legend: the picture palette (2.3).

```
QQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQAMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMAQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQ
QSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSTAMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMAQSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSST
QSSSSSTSSSSSSTSSSSSSSSTSSSSSSSSTAMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMAQSSSSSSSSSTSSSSSSSSTSSSSSSTSSSST
QSSSSSTSSSSSSTSSSSSSSSTSSSSSSSSTAMMMMMMMMMMMMMMMMMMMMMAAAAMMMMMMMMMMMMMMMMMMMMMAQSSSSSSSSSTSSSSSSSSTSSSSSSTSSSST
QSSSSTSSSSSSSTSSSSSSSSTSSSSSSSTAMMMMMMMMMMMMMMMMMMMMMANNNNAMMMMMMMMMMMMMMMMMMMMMAQSSSSSSSSTSSSSSSSSTSSSSSSSTSSST
QSSSSTSSSSSSSTSSSSSSSTSSSSSSSSTAMMMMMMMMMMMMMMMMMMAAANOOOONAAAMMMMMMMMMMMMMMMMMMAQSSSSSSSSSTSSSSSSSTSSSSSSSTSSST
QSSSSTSSSSSSSTSSSSSSSTSSSSSSSTAXXXXXXXXXXXXXXXXXAANNANOOOOPANNAAXXXXXXXXXXXXXXXXXAQSSSSSSSSTSSSSSSSTSSSSSSSTSSST
QSSSSTSSSSSSTSSSSSSSSTSSSSSSSTAMMMMMMMMMMMMMMMAANNOOANOOOOPAOONNAAMMMMMMMMMMMMMMMAQSSSSSSSSTSSSSSSSSTSSSSSSTSSST
QSSSSTSSSSSSTSSSSSSSTSSSSSSSTAMMMMMMMMMMMMMMMANNOOOOANOOOOPAOOOONNAMMMMMMMMMMMMMMMAQSSSSSSSSTSSSSSSSTSSSSSSTSSST
QSSSSTSSSSSSTSSSSSSSTSSSSSSSTAMMMMMMMMMMMMMMANOOOOOOANPOOPPAOOOOOONAMMMMMMMMMMMMMMAQSSSSSSSSTSSSSSSSTSSSSSSTSSST
QSSSSTSSSSSSTSSSSSSTSSSSSSSSTAMMMMMMMMMMMMMANOOOOOOOOAANPAAOOOOOOOONAMMMMMMMMMMMMMAQSSSSSSSSSTSSSSSSTSSSSSSTSSST
QSSSSTSSSSSTSSSSSSSTSSSSSSSTAMMMMMMMMMMMMMANOOOOOOOOOOOAAOOOOOOOOOOONAMMMMMMMMMMMMMAQSSSSSSSSTSSSSSSSTSSSSSTSSST
QSSSSTSSSSSTSSSSSSSTSSSSSSSTAMMMMMMMMMMMMANOOOOOOOOOOOOOOOOOOOOOOOOOPAMMMMMMMMMMMMMAQSSSSSSSSTSSSSSSSTSSSSSTSSST
QSSSSTSSSSSTSSSSSSTSSSSSSSTAMMMMMMMMMMMMMANOOOOOOOOOOOOOOOOOOOOOOOOOPAMMMMMMMMMMMMMMAQSSSSSSSSTSSSSSSTSSSSSTSSST
QSSSTSSSSSSTSSSSSSTSSSSSSSTAMMMMMMMMMMMMMANOOOOAAAAAAAAAAAAAAAAAOOOOPAMMMMMMMMMMMMMMAQSSSSSSSSTSSSSSSTSSSSSSTSST
QSSSTSSSSSSTSSSSSSTSSSSSSTAMMMMMMMMMMMMMMANOOOAQQQQQQQQQQQQQQQQQAOOOPAMMMMMMMMMMMMMMMAQSSSSSSSTSSSSSSTSSSSSSTSST
QSSSTSSSSSTSSSSSSTSSSSSSSTAXXXXXXXXXXXXXXANOOOAQSSSSSSSSSSSSSSSTAOOOPAXXXXXXXXXXXXXXXAQSSSSSSSSTSSSSSSTSSSSSTSST
QSSSTSSSSSTSSSSSSTSSSSSSTAMMMMMMMMMMMMMMMANOOOAQSSSSSSSSSSSSSSSTAOOOPAMMMMMMMMMMMMMMMMAQSSSSSSSTSSSSSSTSSSSSTSST
QSSSTSSSSSTSSSSSTSSSSSSSTAMMMMMMMMMMMMMMMANOOOAQSSSSSSSSSSSSSSSTAOOOPAMMMMMMMMMMMMMMMMAQSSSSSSSSTSSSSSTSSSSSTSST
QSSSTSSSSSTSSSSSTSSSSSSSTAMMMMMMMMMMMMMMMANOOOAQSSSSSSSSSSSSSSSTAOOOPAMMMMMMMMMMMMMMMMAQSSSSSSSSTSSSSSTSSSSSTSST
QSSSTSSSSTSSSSSSTSSSSSSTAMMMMMMMMMMMMMMMMANOOOAQSSSSSSSSSSSSSSSTAOOOPAMMMMMMMMMMMMMMMMMAQSSSSSSSTSSSSSSTSSSSTSST
QSSSTSSSSTSSSSSTSSSSSSSTAMMMMMMMMMMMMMMMMANOOOAQSSSSSSSSSSSSSSSTAOOOPAMMMMMMMMMMMMMMMMMAQSSSSSSSSTSSSSSTSSSSTSST
QSSSTSSSSTSSSSSTSSSSSSTAMMMMMMMMMMMMMMMMMANOOOAQSSSSSSSSSSSSSSSTAOOOPAMMMMMMMMMMMMMMMMMMAQSSSSSSSTSSSSSTSSSSTSST
QSSSTSSSSTSSSSSTSSSSSSTAMMMMMMMMMMMMMMMMMANOOOAQSSSSSSSSSSSSSSSTAOOOPAMMMMMMMMMMMMMMMMMMAQSSSSSSSTSSSSSTSSSSTSST
QSSSTSSSSTSSSSTSSSSSSTAMMMMMMMMMMMMMMMMMMANOOOAQSSSSSSSSSSSSSSSTAOOOPAMMMMMMMMMMMMMMMMMMMAQSSSSSSSTSSSSTSSSSTSST
QSSTSSSSTSSSSSTSSSSSSTAMMMMMMMMMMMMMMMMMMANOOOAQSSSSSSSSSSSSSSSTAOOOPAMMMMMMMMMMMMMMMMMMMAQSSSSSSSTSSSSSTSSSSTST
QSSTSSSSTSSSSTSSSSSSTAXXXXXXXXXXXXXXXXXXXANOOOAQSSSSSSSSSSSSSSSTAOOOPAXXXXXXXXXXXXXXXXXXXXAQSSSSSSSTSSSSTSSSSTST
QSSTSSSSTSSSSTSSSSSTAMMMMMMMMMMMMMMMMMMMMANOOOAQSSSSSSSSSSSSSSSTAOOOPAMMMMMMMMMMMMMMMMMMMMMAQSSSSSSTSSSSTSSSSTST
QSSTSSSSTSSSSTSSSSTAMMMMMMMMMMMMMMMMAAAAMANOOOAQSSSSSSSSSSSSSSSTAOOOPAMMAAAAMMMMMMMMMMMMMMMMAQSSSSSTSSSSTSSSSTST
QSSTSSSTSSSSTSSSSTAMMMMMMMMMMMMMMMMANNNNAANOOOAQSSSSSSSSSSSSSSSTAOOOPAMANNNNAMMMMMMMMMMMMMMMMAQSSSSSTSSSSTSSSTST
QSSTSSSTSSSSTSSSTAMMMMMMMMMMMMMMMMANOOOONANOOOAQSSSSSSSSSSSSSSSTAOOOPAANOOOONAMMMMMMMMMMMMMMMMAQSSSSTSSSSTSSSTST
QSSTSSSTSSSSTSSTAMMMMMMMMMMMMMMMMMANOOOOPANOOOAQSSSSSSSSSSSSSSSTAOOOPAANOOOOPAMMMMMMMMMMMMMMMMMAQSSSTSSSSTSSSTST
QSSTSSSTSSSTSSTAMMMMMMMMMMMMMMMMMMANOOOOONAOOOAQSSSSSSSSSSSSSSSTAOOOPANOOOOOPAMMMMMMMMMMMMMMMMMMAQSSSTSSSTSSSTST
QSSSSSSSSSSSSSTAMMMMMMMMMMMMMMMMMMANOOOOPANOOOAQSSSSSSSSSSSSSSSTAOOOPAANOOOOPAMMMMMMMMMMMMMMMMMMAQSSSSSSSSSSSSST
QSAAAAAAAAAAATAMMMMMMMMMMMMMMMMMMMANOOOOPANOOOAQSSSSSSSSSSSSSSSTAOOOPAANOOOOPAMMMMMMMMMMMMMMMMMMMAQAAAAAAAAAAAST
AANNNNNNNNNNNAMMMMMMMMMMMMMMMMMMMMMANPPPAANOOOAQSSSSSSSSSSSSSSSTAOOOPAMANPPPAMMMMMMMMMMMMMMMMMMMMMANNNNNNNNNNNAA
NNOOOOOOOOOOONAXXXXXXXXXXXXXXXXXXXXXAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAXXXXXXXXXXXXXXXXXXXXXANOOOOOOOOOOONN
NOOOOOOOOOOOOPAMMMMMMMMMMMMMMMMMMMMMMMAQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQAMMMMMMMMMMMMMMMMMMMMMMMMANOOOOOOOOOOOOP
ANPPPPPPPPPPPPAMMMMMMMMMMMMMMMMMMMMMMMAQSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSTAMMMMMMMMMMMMMMMMMMMMMMMMANPPPPPPPPPPPPA
QAAAAAAAAAAAAAMMMMMMMMMMMMMMMMMMMMMMMMAQSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSTAMMMMMMMMMMMMMMMMMMMMMMMMMAAAAAAAAAAAAAT
QSSSSSSSSSSTAMMMMMMMMMMMMMMMMMMMMMMMMMAQSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSTAMMMMMMMMMMMMMMMMMMMMMMMMMMAQSSSSSSSSSST
QSSSSSSSSSSSQAMMMMMMMMMMMMMMMMMMMMMMMMAQSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSTAMMMMMMMMMMMMMMMMMMMMMMMMMAQSSSSSSSSSSST
QSSSSSSSSSSSTAMMMMMMMMMMMMMMMMMMMMMMMMAQSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSTAMMMMMMMMMMMMMMMMMMMMMMMMMAQSSSSSSSSSSST
QSSSSSSSSSSSTAMMMMMMMMMMMMMMMMMMMMMMMMAQAAAAATTTTTTTTTTTTTTTTTTTTTAAAAATAMMMMMMMMMMMMMMMMMMMMMMMMMAQSSSSSSSSSSST
QSSSSSSSSSSSSQAMMMMMMMMMMMMMMMMMMMMMMMMANNNNNAAAAAAAAAAAAAAAAAAAAANNNNNAMMMMMMMMMMMMMMMMMMMMMMMMMAQSSSSSSSSSSSST
QSSSSSSSSSSSSTAMMMMMMMMMMMMMMMMMMMMMMMMANOOOPAMMMMMMMMMMMMMMMMMMMANOOOPAMMMMMMMMMMMMMMMMMMMMMMMMMAQSSSSSSSSSSSST
QSSSSSSSSSSSSTAXXXXXXXXXXXXXXXXXXXXXXXXANOOOPAXXXXXXXXXXXXXXXXXXXANOOOPAXXXXXXXXXXXXXXXXXXXXXXXXXAQSSSSSSSSSSSST
QSSSSSSSSSSSSTAMMMMMMMMMMMMMMMMMMMMMMMMANOOOPAMMMMMMMMMMMMMMMMMMMANOOOPAMMMMMMMMMMMMMMMMMMMMMMMMMAQSSSSSSSSSSSST
QSSSSSSSSSSSSSQAMMMMMMMMMMMMMMMMMMMMMMMANOOOPAMMMMMMMMMMMMMMMMMMMANOOOPAMMMMMMMMMMMMMMMMMMMMMMMMAQSSSSSSSSSSSSST
QSSSSSSSSSSSSSTAMMMMMMMMMMMMMMMMMMMMMMMANOOOPAMMMMMMMMMMMMMMMMMMMANOOOPAMMMMMMMMMMMMMMMMMMMMMMMMAQSSSSSSSSSSSSST
QSSSSSSSSSSSSSTAMMMMMMMMMMMMMMMMMMMMMMMANOOOPAMMMMMMMMMMMMMMMMMMMANOOOPAMMMMMMMMMMMMMMMMMMMMMMMMAQSSSSSSSSSSSSST
QSSSSSSSSSSSSSSQAMMMMMMMMMMMMMMMMMMMMMMANOOOPAMMMMMMMMMMMMMMMMMMMANOOOPAMMMMMMMMMMMMMMMMMMMMMMMAQSSSSSSSSSSSSSST
QSSSSSSSSSSSSSSTAMMMMMMMMMMMMAAAAAAAAAAANOOOPAAAAAAAAAAAAAAAAAAAAANOOOPAAAAAAAAAAAMMMMMMMMMMMMMAQSSSSSSSSSSSSSST
QSSSSSSSSSSSSSSTAMMMMMMMMMMMAKKKKKKKKKKANPPPPAKKKKKKKKKKKKKKKKKKKANPPPPAKKKKKKKKKKAMMMMMMMMMMMMAQSSSSSSSSSSSSSST
QSSSSSSSSSSSSSSSQAMMMMMMMMMMAKLLLLLLLLLLAAAAALLLLLLLLLLLLLLLLLLLLLAAAAALLLLLLLLLLMAMMMMMMMMMMMAQSSSSSSSSSSSSSSST
QSSSSSSSSSSSSSSSTAMMMMMMMMMMAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMAMMMMMMMMMMMAQSSSSSSSSSSSSSSST
QSSSSSSSSSSSSSSSTAXXXXXXXXXXAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMAXXXXXXXXXXXAQSSSSSSSSSSSSSSST
QSSSSSSSSSSSSSSSSQAMMMMMMMMMAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMAMMMMMMMMMMAQSSSSSSSSSSSSSSSST
QSSSSSSSSSSSSSSSSTAMMMMMMMMMAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMAMMMMMMMMMMAQSSSSSSSSSSSSSSSST
QSSSSSSSSSSSSSSSSTAMAAAAAAAAAKMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMAAAAAAAAAMMAQSSSSSSSSSSSSSSSST
QSSSSSSSSSSSSSSSSSQAKKKKKKKKKAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKKKKKKKKKAAQSSSSSSSSSSSSSSSSST
QSSSSSSSSSSSSSSSSSTAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMAAQSSSSSSSSSSSSSSSSST
QSSSSSSSSSSSSSSSSSTAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMAAQSSSSSSSSSSSSSSSSST
QSSSSSSSSSSSSSSSSSSAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMAQSSSSSSSSSSSSSSSSSST
QTTTTTTTTTTTTTTTTTTAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMAQTTTTTTTTTTTTTTTTTTT
AAAAAAAAAAAAAAAAAAAAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMAAAAAAAAAAAAAAAAAAAAA
XXXXXXXXXXXXXXXXXXXAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMAXXXXXXXXXXXXXXXXXXXX
MMMMMMMMMMMMMMMMMMMAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMAMMMMMMMMMMMMMMMMMMMM
MMMMMMMMMMMMMMMMMMMAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMAMMMMMMMMMMMMMMMMMMMM
MMMMMMMMMMMMMMMMMMMAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMAMMMMMMMMMMMMMMMMMMMM
MMMMMMMMMMMMMMMMMMMAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMAMMMMMMMMMMMMMMMMMMMM
MMMMMMMMMMMMMMMMMMMAKMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMAMMMMMMMMMMMMMMMMMMMM
```

#### pic_throneroom_table (48 x 28)

Legend: the picture palette (2.3).

```
QQQQQQQQQQQQQQAMMMMMMMMAAMMMMMMMMAQQQQQQQQQQQQQQ
QSSSSSSSSSSSTAMMMMMMMMANNAMMMMMMMMAQSSSSSSSSSSST
QSSSSSSSSSSSTAMMMMMAAAANPAAAAMMMMMAQSSSSSSSSSSST
QSSSSSSSSSSTAMMMMMANNNANPANNNAMMMMMAQSSSSSSSSSST
QSSSSSSSSSSTAMMMMANOOOOAAOOOONAMMMMAQSSSSSSSSSST
QSSSSSSSSSTAMMMMMANOOOOOOOOOOPAMMMMMAQSSSSSSSSST
QSSSSSSSSSTAMMMMMANOQQQQQQQOPAMMMMMMAQSSSSSSSSST
QSSSSSSSSSTAMMMMMANOQSSSSSTOPAMMMMMMAQSSSSSSSSST
QSSSSSSSSTAMMMMMMANOQSSSSSTOPAMMMMMMMAQSSSSSSSST
QSSSSSSSSTAMMMMMMANOQSSSSSTOPAMMMMMMMAQSSSSSSSST
QSSSSSSSTAMMMMMAAANOQSSSSSTOPAMAAMMMMMAQSSSSSSST
QSSSSSSTAMMMMMANNANOQSSSSSTOPAANNAMMMMMAQSSSSSST
QSSSSSTAMMMMMMANONAOQSSSSSTOPANOPAMMMMMMAQSSSSST
AAAAAAAMMMMMMMANPPAAAAAAAAAAAANPPAMMMMMMMAAAAAAA
NNNNNNAMMMMMMMMAAAQQQQQQQQQQQQAAAMMMMMMMMANNNNNN
AAAAAAMMMMMMMMMAQSSSSSSSSSSSSSTAMMMMMMMMMMAAAAAA
QSSSSQAMMMMMMMMAQAATTTTTTTTTAATAMMMMMMMMMAQSSSST
QSSSSTAMMMMMMMMMANNAAAAAAAAANNAMMMMMMMMMMAQSSSST
QSSSSTAMMMMMMMMMANPAMMMMMMMANPAMMMMMMMMMMAQSSSST
QSSSSSQAMMMMAAAAANPAAAAAAAAANPAAAAAMMMMMAQSSSSST
QSSSSSTAMMMAKKKKANPAKKKKKKKANPAKKKKAMMMMAQSSSSST
QSSSSSTAMMMAKLLLLAALLLLLLLLLAALLLLMAMMMMAQSSSSST
QSSSSSSQAAAAKMMMMMMMMMMMMMMMMMMMMMMAAAAAQSSSSSST
QSSSSSSAKKKKAAAAAAAAAAAAAAAAAAAAAAAKKKKAQSSSSSST
QTTTTTTAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMAQTTTTTTT
AAAAAAAAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMAAAAAAAAA
MMMMMMMAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMAMMMMMMMM
MMMMMMMAKMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMAMMMMMMMM
```

#### pic_witch_zoom (112 x 72)

Legend: the picture palette (2.3).

```
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAAAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAEEEAXXXXXXXXXXXXXKXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAEFFEAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXKXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAEFFFGAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXNXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAEFFFGAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAXXXXXXXXXXXXXXX
XXXXXXXXXXXXXNNXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAAAXXXXXXXAEGGAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAVAAAXXXXXXXXXXXX
XXXXXXXXXXXXNNOXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAEEEAXXXXXXXAAAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAVVVVAAXXXXXXXXXX
XXXXXXXXXXXNNOXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAEFFFEAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAVWWWWVVAAXXXXXXXX
XXXXXXXXXXNNNOXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAEFFFFEAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAVWWWWWWVVAAXXXXXX
XXXXXXXXXXNNNOXXXXXXXXXXXXXXXXKXXXXXXXXXXXXXXXXAEFFFFFGAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAVWWWWWWWWWVVAXXXXX
XXXXXXXXXNNNNOXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAEFFFGAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAVWWWWWWWXXAAXXXXXX
XXXXXXXXXNNNNOXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAEGFGGAAAAAAAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAVWWWWWWXAAXXXXXXXX
XXXXXXXXXNNNNOXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAAEAAAEEEEEEAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAVWWWWWWXAXXXXXXXXXX
XXXXXXXXXNNNNNNXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAXAEFFFFFFEAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAVWWWWWWXAXXXXXXXXXX
XXXXXXXXXNNNNNOXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAEFFFFFFFEAXXXXXXXXXXXXXXXXXXXXXXXXXXXAVWWWWWWWXAXXXXXXXXXX
XXXXXXXXXNNNNNNNXXXXXXXXXXXXXXXXXXXXXXXXXXAAAAAXXXXXAEFFFFFFFFGAXXXXXXXXXXXXXXXXXXXXXXXXXXXAVWWWWWWWWVAXXXXXXXXX
XXXXXXXXXXNNNNNNNXXXXXXXXXXXXXXXXXXXXXXXXAEEEEEAXXXXAEFFFFFFFFGAXXXXXXXXXXXXXXXXXXXXXXXXXXAVWWWWWWWWWXAXXXXXXXXX
XXXXXXXXXXNNNNNNNNNXXXXXXNXXXXXXXXXXXXXXAEFFFFFEAAAAAEFFFFFFFFGAXXXXXXXXXXXXXXXXXXXXXXXXXXAVWWWWWWWWWXAXXXXXXXXX
XXXXXXXXXXXNNNNNNNNNNNNNNXXXXXXXXXXXAAAAAEFFFFFFEALLLAEFFFFFFFGAAAAAAAAAXXXXXXXXXXXXXXXXXXAVWWWWWWWWWXAXXXXXXXXX
XXXXXXXXXXXXNNNNNNNNNNNOXXXXXXXXAAAALLLLAEFFFFFFGAMMMAEFFFFFFGAMLLLLLLLLAAAAXXXXXXXXXXXXXAVWWWWWWWWWWXAXXXXXXXXX
XXXXXXXXXXXXXNONNNNNNOOXXXXXXAAALLLLMMMMAEFFFFFFGAFFFFAEGFFGGAFFFFMMMMMMLLLLAAXXXXXXXXXXXAVWWWWWWWWWWWVAXXXXXXXX
XXXXXXXXXXXXXXXNOOOOOXXXXXXXALLLMMMMFFFFAEFFFFFGAFFFFFFAAEGAAFFFFFFFFFFFMMMMLLAAXXXXXXXXAVWWWWWWWWWWWWXAXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXALMMMMFFFFFFFFAEGGGGAFFFFFFFFFAAFFFFFFFFFFFFFFFFMMMLLAXXXXXXXAVWWWWWWWWWWWWXAXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXALMMMFFFFFFFFFFFAAAAAFFFFFFFFFFFFFFFFFFFFFFFFFFFFFMMMMLAXXXXXAVWWWWWWWWWWWWWXAXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXALMMMMFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFMMMXAXXXXXXAVWWWWWWWWWWWWWWVAXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXALXMMMMFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFMMMMLAXXXXXXAVWWWWWWWWWWWWWWWXAXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXAALXXMMMMFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFMMMMXXXXALXXXXXXAVWWWWWWWWWWWWWWWXAXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAAALXXXXMMMMMMMMFFFFFFFFFFFFFFFFMMMMMMMXXXXXAAAAXXLXXXXXAVWWWWWWWWWWWWWWWXAXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXALMAAAAALXXXXXXXXXXXMMMMMMMMXXXXXXXXXXXAAAAAMLAXXXXLXXXAVAOOOOOOOOOOOOOOOXAXXXXXXX
XXXXXXKXXXXXXXXXXXXXXXXXXXXXXALMMMMMMMAAAAAAAAAAAALXXXXXXXAAAAAAAAAAAMMMMMMMLAXXXXLXAAAVOOOOOOOOOOOOOOOAAAAXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXALMMMMMMMMMMMMMMMMMMMMAAAAAAAAMMMMMMMMMMMMMMMMMMMLAXXAALVVVWOOOOOOOOOOOOOOOVVVVAAXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXALMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMLAAVVLWWWWWWWWWWWWWWWWWWWWWWWVVAXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXALMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMXAVWWWLLWWWWWWWWWWWWWWWWWWWWWWWVAX
XXXXXXXXXXXXXXXXXXXXXXXXXXXALMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMAVWWWWWWWWWWWWWWWWWWWWWWWWWWWWWVA
XXXXXXXXXXXXXXXXXXXXXXXXXXALMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMAVWWWWWWWWWWWWWWWWWWWWWWWWWWWWWXA
XXXXXXXXXXXXXXXXXXXXXXXXXXALMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMAVXWWWWWWWWWWWWWWWWWWWWWWWWWWWXAX
XXXXXXXXXXXXXXXXXXXXXXXXXXALMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMAAVXWWWWWWWWWWWWWWWWWWWWWWXXXAXX
XXXXXXXXXXXXXXXXXXXXXXXXXXALMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMXAAAVXXXXWWWWWWWWWWWWXXXXXAAAXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXALMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMXAXXAAAAAVXXXXXXXXXXXAAAAAXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXALMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMXAXXXXXXXAAAAAAAAAAAAXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXALMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMXAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXALMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMXAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXALMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMXAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXALMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMXAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXALMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMXAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXALMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMXAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXALMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMXAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXALMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMXAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXALMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMXAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXALMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMXXAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXALXMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMXAAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAALMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMXXAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXALXXMMMMMMMMMMMMMMMMMMMMMMMMMMMMXXAAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAAAAAAMMMMMMMMMMMMMMMMMMMMMMXXXAAAAAAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXALLLLLAXXMMMMMMMMMMMMMMMXXXXAAAALLLLLAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAALMMMXAAALXXXXXXXXXXXXXXAAAAAAAALMMMXAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMALMMMXAMMAAAAAAAAAAAAAAAOOOSMMMALMMMXAMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMM
MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMALMMMXAMMMMNOOOOOONMMMNOOOOONMMALMMMXAMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMX
MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMNALMMMXAMMMNOOOOOOOSMMMNOOOOOONMALMMMXAMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMX
MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMNALMMMXANMMNOOOOOOOSMMNOOOOOOOSNALMMMXANMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMX
MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMNSALXXXXASNNSSSSSSSSSNMNSSSSSSSSNALXXXXASNMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMX
MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMAAAAAMMMMMMMMMMMMMMMMMMMMMMMMMMAAAAAMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMX
MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMX
MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMX
MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMX
MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMX
MXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
```

#### pic_witch_table (48 x 28)

Legend: the picture palette (2.3).

```
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXEEXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXEGXXXXXXXXXXXXXAAXXXXX
XXXXXXXXXXXXXXXXXXXXXEEXXXXXXXXXXXXXXXXXAVVAAXXX
XXXXXXXXXXXXXXXXXXXXXEGXXXXXXXXXXXXXXXXXAVWVVAXX
XXXXXXXXXXXXXXXXXXXXXEGXEEXXXXXXXXXXXXXAVWWXAXXX
XXXXXXXXXXXXXXXXXXXXXXXEFFEXXXXXXXXXXXXAVWXAXXXX
XXXXXXXXXXXXXXXXAAEEEAAEFFGAAAAXXXXXXXAVWWWVAXXX
XXXXXXXXXXXXAAAALLEFGLLEFGGLLLLAAAXXXXAVWWWXAXXX
XXXXXXXXXXXALLFFFFEGGFFFEFFFFFFFLLAXXAVWWWWXAXXX
XXXXXXXXXXXALXFFFFFFFFFFFFFFFFFFXXAXXAVWWWWXAXXX
XXXXXXXXXXXXAALXXXFFFFFFFFFFXXXXAALXAOOOOOOOAAXX
XXXXXXXXXXXXALAAAAAAAAAAAAAAAAAALAALAVVVVVVVVAAX
XXXXXXXXXXXALMMMMMMMMMMMMMMMMMMMMAVVLWWWWWWWWVVA
XXXXXXXXXXXALMMMMMMMMMMMMMMMMMMMMAVXLWWWWWWWWWXA
XXXXXXXXXXXALMMMMMMMMMMMMMMMMMMMMMAAVXXXXXXXXXAX
XXXXXXXXXXXALMMMMMMMMMMMMMMMMMMMMMXAAAAAAAAAAAXX
XXXXXXXXXXXALMMMMMMMMMMMMMMMMMMMMXAXXXXXXXXXXXXX
XXXXXXXXXXXALMMMMMMMMMMMMMMMMMMMMXAXXXXXXXXXXXXX
XXXXXXXXXXXXALXMMMMMMMMMMMMMMMMMXAXXXXXXXXXXXXXX
XXXXXXXXXXXXXAALAAMMMMMMMMMMMAAXAXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXALLAXMMMMMMXXALLAXXXXXXXXXXXXXXXX
AAAAAAAAAAAAAAAALXAALXXXXXAAALXAAAAAAAAAAAAAAAAA
MMMMMMMMMMMMMMMALXAMAAAAAAOSALXAMMMMMMMMMMMMMMMM
MMMMMMMMMMMMMMMNAASNNSSSMNSSNAASNMMMMMMMMMMMMMMX
MMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMX
MXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
```

#### pic_library_zoom (112 x 72)

Legend: the picture palette (2.3).

```
JJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJAHHAJJJJJJJJJJJAHHHAJJJJJJJJJJ
JJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJAHIJAJJJJJJJJJJJAHIJAJJJJJJJJJJ
JJJJJJJJJJJAAAAAJJJJJJJJJJJJJJJJAAAJJJJJJJJJJJJJJJJAAAAJJJJJJJJJJJJJJJJAAAAJJJJJJAHIJAJJJJJJAAAJJAHIJAJJJJJJJJJJ
JJAAAAJJJJABBBBBAJJJJJAAAAJJJJJAQQQAJJJJJJAAAJJJJJAEEEEAJJJJJAAAAAJJJJABBBBAJJJJJAHIJAJJJJJAQQQAJAHIJAAAAJJJJJJJ
JAQQQQAJJJABKKKLAJJJJAEEEEAJJJJAQSTAJJJJJABBBAJJJJAEFFGAJJJJAQQQQQAJJJABKKLAJJJJAAHIJAJJJJJAQSTAJAHJABBBBAJJJJJJ
JAQSSTAJJJABKKKLAAAAJAEFFGAJJJJAQSTAAAAAAABKLAJJJJAEFFGAJAAAAQSSSTAJJJABKKLAAAAAAAHIJAJJJJJAQSTAAAHJABKKLAJJJJJJ
JAQSSTAAAAAOOOOOANNNAAEFFGAAAAAAOOOAQQQQQABKLAAAAAAOOOOAAUUUAQSSSTAAAAAOOOOANNNNAAHIJAAAAAJAOOOAQAHJABKKLAAAAJJJ
JAOOOOAQQQABKKKLANOPAAOOOOAUUUUAQSTAQRRRJAOOOANNNNAEFFGAAUVWAOOOOOAQQQABKKLANOOPAAHIJAUUUUAAQSTAQAHJAOOOOANNNAJJ
JAQSSTAQRJABKKKLANOPAAEFFGAUVVWAQSTAQRRRJABKLANOOPAEFFGAAUVWAQSSSTAQRJABKKLANOOPAAHIJAVVVWAAQSTAQAHJABKKLANOPAJJ
JAQSSTAQRJABKKKLAOOOAAEFFGAUVVWAQSTAOOOOOABKLANOOPAEFFGAAOOOAQSSSTAQRJABKKLAOOOOAAHHHHHHHHHHHHHHHHHHABKKLANOPAJJ
JAQSSTAOOOABKKKLANOPAAEFFGAOOOOAQSTAQRRRJABKLAOOOOAEFFGAAUVWAQSSSTAOOOABKKLANOOPAAHHHHHHHHHHHHHHHHHHABKKLAOOOAJJ
JAQSSTAQRJABKKKLANOPAAEFFGAUVVWAQSTAQRRRJABKLANOOPAEFFGAAUVWAQSSSTAQRJABKKLANOOPAAHJAUVVVWAAQSTAAHIJABKKLANOPAJJ
JAQSSTAQRJABKKKLANOPAAEFFGAUVVWAQSTAQRRRJABKLANOOPAEFFGAAUVWAQSSSTAQRJABKKLANOOPAAHJAUVVVWAAQSTAAHIJABKKLANOPAJJ
JAQSSTAQRJABKKKLANOPAAEFFGAUVVWAQSTAQRRRJABKLANOOPAEFFGAAUVWAQSSSTAQRJABKKLANOOPAAHJAUVVVWAAQSTAAHIJABKKLANOPAJJ
JAQSSTAQRJABKKKLANOPAAEFFGAUVVWAQSTAQRRRJABKLANOOPAEFFGAAUVWAQSSSTAQRJABKKLANOOPAHIJAUVVVWAAQSTAAHIJABKKLANOPAJJ
JAQSSTAQRJABKKKLANOPAAEFFGAUVVWAQSTAQRRRJABKLANOOPAEFFGAAUVWAQSSSTAQRJABKKLANOOPAHIJAUVVVWAAQSTAAHIJABKKLANOPAJJ
JAQSSTAQRJABKKKLANOPAAEFFGAUVVWAQSTAQRRRJABKLANOOPAEFFGAAUVWAQSSSTAQRJABKKLANOOPAHIJAUVVVWAAQSTAAHIJABKKLANOPAJJ
JAQSSTAQRJABKKKLANOPAAEFFGAUVVWAQSTAQRRRJABKLANOOPAEFFGAAUVWAQSSSTAQRJABKKLANOOPAHIJAUVVVWAAQSTAAHIJABKKLANOPAJJ
JAQSSTAQRJABKKKLANOPAAEFFGAUVVWAQSTAQRRRJABKLANOOPAEFFGAAUVWAQSSSTAQRJABKKLANOOPAHIHHHHHHHHHHHHHHHHAABKKLANOPAJJ
JAQSSTAQRJABKKKLANOPAAEFFGAUVVWAQSTAQRRRJABKLANOOPAEFFGAAUVWAQSSSTAQRJABKKLANOOPAHIHHHHHHHHHHHHHHHHAABKKLANOPAJJ
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAHIJAAAAAAAAAAAAAHJAAAAAAAAAAAAA
HHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHAHIJAHHHHHHHHHHHAHJAHHHHHHHHHHHH
HJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJAHJAJJJJJJJJJJJJAHJAJJJJJJJJJJJJ
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAHJAAAAAAAAAAAAAHIJAAAAAAAAAAAAA
JANNNNNAJJJJJJJJJJJJJJAQQQAJJJJJJJJJJJJJJAUUUUAJJJJJJJJJJJJJJANNNNAJJJJJJJJJJJJJAHJAQAJJJJJJJJJAHIJAAUUUUUAJJJJJ
JANOOOPAJJJJAAAAJJJJJJAQRJAJJJJJJAAAJJJJJAUVVWAJJJJJAAAAAJJJJANOOPAJJJJJAAAJJJJJAHJAJAJJJJJJAAAAHIJAAUVVVWAJJJJJ
JANOOOPAJJJAUUUUAJJJJJAQRJAJJJJJANNNAJJJJAUVVWAJJJJAQQQQQAJJJANOOPAJJJJAUUUAJJJJAHJAJAJJJJJANNNAHIJAAUVVVWAJJJJJ
JAOOOOOAAAAAUVVWAJAAAAAOOOAAAAAAANOPAAAAAAOOOOAAAAJAQRRRJAAAAAOOOOAAAAAAUVWAAAAAHIHHHHHHHHHHHHHHHHHAAOOOOOAAAAJJ
JANOOOPAEEEAUVVWAAQQQQAQRJABBBBBANOPAEEEEAUVVWAQQQAAQRRRJABBBANOOPAEEEEAUVWAQQQAHIHHHHHHHHHHHHHHHHHAAUVVVWAQQQAJ
JANOOOPAEFGAOOOOAAQSSTAQRJABKKKLAOOOAEFFGAUVVWAQSTAAOOOOOABKLANOOPAEFFGAOOOAQSSAHIJAJAABKKLAOOOAHIJAAUVVVWAQSTAJ
JANOOOPAEFGAUVVWAAQSSTAQRJABKKKLANOPAEFFGAUVVWAQSTAAQRRRJABKLANOOPAEFFGAUVWAQSSAHIJAJAABKKLANOOAHIJAAUVVVWAQSTAJ
JANOOOPAOOOAUVVWAAOOOOAQRJAOOOOOANOPAOOOOAUVVWAOOOAAQRRRJAOOOANOOPAOOOOAUVWAOOOAHIJAJAAOOOOANOOAHJAOAUVVVWAOOOAJ
JANOOOPAEFGAUVVWAAQSSTAQRJABKKKLANOPAEFFGAUVVWAQSTAAQRRRJABKLANOOPAEFFGAUVWAQSSAHIJAJAABKKLANOOAHJAGAUVVVWAQSTAJ
JANOOOPAEFGAUVVWAAQSSTAQRJABKKKLANOPAEFFGAUVVWAQSTAAQRRRJABKLANOOPAEFFGAUVWAQSSAHIJAJAABKKLANOOAHJAGAUVVVWAQSTAJ
JANOOOPAEFGAUVVWAAQSSTAQRJABKKKLANOPAEFFGAUVVWAQSTAAQRRRJABKLANOOPAEFFGAUVWAQSSAHIJAJAABKKLANOOAHJAGAUVVVWAQSTAJ
JANOOOPAEFGAUVVWAAQSSTAQRJABKKKLANOPAEFFGAUVVWAQSTAAQRRRJABKLANOOPAEFFGAUVWAQSSAHJARJAABKKLANOOAHJAGAUVVVWAQSTAJ
JANOOOPAEFGAUVVWAAQSSTAQRJABKKKLANOPAEFFGAUVVWAQSTAAQRRRJABKLANOOPAEFFGAUVWAQSSAHHHHHHHHHHHHHHHHHHAGAUVVVWAQSTAJ
JANOOOPAEFGAUVVWAAQSSTAQRJABKKKLANOPAEFFGAUVVWAQSTAAQRRRJABKLANOOPAEFFGAUVWAQSSAHHHHHHHHHHHHHHHHHHAGAUVVVWAQSTAJ
JANOOOPAEFGAUVVWAAQSSTAQRJABKKKLANOPAEFFGAUVVWAQSTAAQRRRJABKLANOOPAEFFGAUVWAQSSAHJARJAABKKLANOAHIJAGAUVVVWAQSTAJ
JANOOOPAEFGAUVVWAAQSSTAQRJABKKKLANOPAEFFGAUVVWAQSTAAQRRRJABKLANOOPAEFFGAUVWAQSSAHJARJAABKKLANOAHIJAGAUVVVWAQSTAJ
JANOOOPAEFGAUVVWAAQSSTAQRJABKKKLANOPAEFFGAUVVWAQSTAAQRRRJABKLANOOPAEFFGAUVWAQSAHIJARJAABKKLANOAHIJAGAUVVVWAQSTAJ
JANOOOPAEFGAUVVWAAQSSTAQRJABKKKLANOPAEFFGAUVVWAQSTAAQRRRJABKLANOOPAEFFGAUVWAQSAHIJARJAABKKLANOAHIJAGAUVVVWAQSTAJ
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAHIJAAAAAAAAAAAAAHIJAAAAAAAAAAAAAA
HHHHHHHHABAAAAAHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHAAAABAHHHHHHHHHHHHHHHHHHHAHIJAHHHHHHHHHHHAHIJAHHHHHHHHHHHHH
HJJJJJJJABBBBBBAAAAJJJJJJJJJJJJJJJJJJJJJJJJJJJJJAAAAABBBBKAJJJJJJJJJJJJJJJJJJJAHIJAJJJJJJJJJJJAHJAJJJJJJJJJJJJJJ
AAAAAAAAABBBBBBBBBBAAAAAAAAAAAAAAAAAAAAAAAAAAAAABBBBBBBBBKAAAAAAAAAAAAAAAAAAAAAHHHHHHHHHHHHHHHHHHAAAAAAAAAAAAAAA
JJAAAAJJABBBBBBBBBBBBBBAAAAJJJJAQQQQAJJJAAAABBBBBBBBBBBBBKAJJJAAAJJJJJJABBBAJJAHHHHHHHHHHHHHHHHHHAJJJAAAAJJJJJJJ
JAQQQQAJABBBBMMMMBBBBBBBBBBAAAAAQSSTAAAABBBBBBBBBBBMMMMBBKAJJAQQQAJJJJJABKLAJJAHIJAEEEAJJJAQSSAHJAJJABBBBAJJJJJJ
JAQSSTAJABBBBBBBBMMMMBBBBBBBBBBBAAAABBBBBBBBBBBMMMMBBBBBBKAAAAQSTAJJJJJABKLAAAAHJAEFFGAJJJAQSSAHJAAAABKKLAJJJJJJ
JAQSSTAAABBBBMBBBBBBBMMMMBBBBBBBBBABBBBBBBBMMMMBBBBBBBMBBKAUUAQSTAAAAAAAOOOANNAHJAEFFGAAAAAOOAHIJAQQABKKLAAAAAJJ
JAOOOOAQABBBBBMMMMMBBBBBBMMMMMBBBBABBBMMMMMBBBBBBMMMMMBBBKAVWAOOOAQQQQQABKLANOAHJAOOOOAUUUAQSAHIJARJAOOOOANNNNAJ
JAQSSTAQABBBBBBBBBBMMMMBBBBBBBBBBBABBBBBBBBBBMMMMBBBBBBBBKAVWAQSTAQRRRJABKLANOAHJAEFFGAUVWAQSAHIJARJABKKLANOOPAJ
JAQSSTAQABBBBMMMBBBBBBBMMMMMBBBBBBABBBBBMMMMMBBBBBBBMMMBBKAOOAQSTAQRRRJABKLAOOAHJAEFFGAUVWAQSAHIJAOOABKKLANOOPAJ
JAQSSTAOOABKKKBBMMMMMBBBBBBBMMBBBBABBBMMBBBBBBBMMMMMBKKKKAVVWAQSTAOOOOOABKLANAHIJAEFFGAOOOAQSAHIJARJABKKLAOOOOAJ
JAQSSTAQRRAAAABKKKBBBMMMMBBBBBBBBBABBBBBBBBMMMMBBKKKKAAAAUVVWAQSTAQRRRJABKLANAHIHHHHHHHHHHHHHHHHJARJABKKLANOOPAJ
JAQSSTAQRRJAABAAAABKKKKBBMMMMMBBBBABBBMMMMMBKKKKKAAAAFFGAUVVWAQSTAQRRRJABKLANAHIHHHHHHHHHHHHHHHHJARJABKKLANOOPAJ
JAQSSTAQRRJAABKLANAAAAABKKKBBBBBBBABBBBBKKKKAAAAAOPAEFFGAUVVWAQSTAQRRRJABKLANAHIJAEFFGAUVWAQSAHIJARJABKKLANOOPAJ
JAQSSTAQRRJAABKLANOOOPAAAAABKKKBBBABKKKKAAAAKLAANOPAEFFGAUVVWAQSTAQRRRJABKLANAHIJAEFFGAUVWAQSAHJAQRJABKKLANOOPAJ
JAQSSTAQRRJAABKLANOOOPAEFGAAAAABKKAKAAAAABKKKLAANOPAEFFGAUVVWAQSTAQRRRJABKLANAHIJAEFFGAUVWAQSAHJAQRJABKKLANOOPAJ
JAQSSTAQRRJAABKLANOOOPAEFGAUVAIAAAAAAQRJABKKKLAANOPAEFFGAUVVWAQSTAQRRRJABKLANAHIJAEFFGAUVWAQSAHJAQRJABKKLANOOPAJ
JAQSSTAQRRJAABKLANOOOPAEFGAUVAIJJJXAAQRJABKKKLAANOPAEFFGAUVVWAQSTAQRRRJABKLANAHIJAEFFGAUVWAQSAHJAQRJABKKLANOOPAJ
JAQSSTAQRRJAABKLANOOOPAEFGAUVAIJJJXAAQRJABKKKLAANOPAEFFGAUVVWAQSTAQRRRJABKLANAHJAAEFFGAUVWAQSAHJAQRJABKKLANOOPAJ
JAQSSTAQRRJAABKLANOOOPAEFGAUVAIJJJXAAQRJABKKKLAANOPAEFFGAUVVWAQSTAQRRRJABKLANAHJAAEFFGAUVWAQAHIJAQRJABKKLANOOPAJ
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAIJJJXAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAHHHHHHHHHHHHHHHHHHAAAAAAAAAAAAAAAA
HHHHHHHHHHHHHHHHHHHHHHHHHHHHHAIJJJXAHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHAHHHHHHHHHHHHHHHHHHAHHHHHHHHHHHHHHH
HJJJJJJJJJJJJJJJJJJJJJJJJJJJJAIJJJXAJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJAHJAJJJJJJJJJJJAHIJAJJJJJJJJJJJJJJJ
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAIJJJXAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAHJAAAAAAAAAAAAAHIJAAAAAAAAAAAAAAAA
JJJJJJJJJJJJJJJJJJJJJJJJJJJJJAIJJJXAJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJAHIJAJJJJJJJJJJJAHIJAJJJJJJJJJJJJJJJ
JJJJJJJJJJJJJJJJJJJJJJJJJJJJJAIJJJXAJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJAHIJAJJJJJJJJJJJAHIJAJJJJJJJJJJJJJJJ
JJJJJJJJJJJJJJJJJJJJJJJJJJJJJAIJJJXAJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJAHIJAJJJJJJJJJJJAHIJAJJJJJJJJJJJJJJJ
JJJJJJJJJJJJJJJJJJJJJJJJJJJJJAIJJJXAJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJAHIJAJJJJJJJJJJJAHJAJJJJJJJJJJJJJJJJ
JJJJJJJJJJJJJJJJJJJJJJJJJJJJJAIXXXXAJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJAHJJAJJJJJJJJJJJAHJAJJJJJJJJJJJJJJJJ
```

#### pic_library_table (48 x 28)

Legend: the picture palette (2.3).

```
JJAAAJJJJAAJJJJJJAAJJJJAAAJJJJAAJJAHHAAJJAHAAAAJ
JAQQQAAAABBAAAAJAEEAAAAQQQAAAABBAAAHAEEAJAHAQQQA
JAQSTAQQABLANNNAAEGAUUAQSTAQQABLANAHAEGAAAHAQSTA
JAQSTAQJABLANOPAAEGAUWAQSTAQJABLANAHAEGAAAHAQSTA
JAQSTAQJABLANOPAAEGAUWAQSTAQJABLANAHAEGAAHJAQSTA
JAQSTAQJABLANOPAAEGAUWAQSTAQJABLANAHAEGAAHJAQSTA
JAQSTAQJABLANOPAAEGAUWAQSTAQJABLANAHHHHHHHHAQSTA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAHAAAAAHJAAAAA
HHHHHAAHHHHHHHHHHHHAAAHHHHHHHHHHHAHJAHHHAHJAHHHH
AAAAAQQAAAAAAAAAAAAUUUAAAAAAAAAAAAHJAAAAAHJAAAAA
JJAAAQJABBBANNAAAJAUVWAQQAQQAAAAAAHJAEAUAHAJAAJJ
JAQQAQJABKLANPAEEAAUVWAQTAQJABBBAAHHHHHHHHHAQQAJ
JAQTAQJABKLANPAEGAAUVWAQTAQJABKLAAHJAGAUAHAAQTAJ
JAQTAQJABKLANPAEGAAUVWAQTAQJABKLAAHAEGAUAHAAQTAJ
JAQTAQJABKLANPAEGAAUVWAQTAQJABKLAAHAEGAUAHAAQTAJ
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAHAAAAAAHAAAAAA
HHHHAAAHHHHHHHHHHHHHHHAAAHHHHHHHHAHAHHHHAHAHHHHH
AAAABBBAAAAAAAAAAAAAAABBBAAAAAAAAAHHHHHHHHAAAAAA
JJJABBBBBBBBAAAAABBBBBBBKAJJJJJJJAHAJJJAHJAJJJJJ
JJJABBBBBBBBBBABBBBBBBBBKAJJJJJJJAHAJJJAHJAJJJJJ
JJJABKKKBBBBBBABBBBBBKKKKAJJJJJJAHJAJJJAHJAJJJJJ
JJJJAAAABKKKBBABBKKKKAAAAJJJJJJJAHJAJJJAHJAJJJJJ
JJJJJJJJAAAABKAKKAAAAJJJJJJJJJJJAHHHHHHHHHJJJJJJ
JJJJJJJJJJJAAAAAAJJJJJJJJJJJJJJJAHJAJJJAHAJJJJJJ
JJJJJJJJJJJAIJXAJJJJJJJJJJJJJJJJAHJAJJJAHAJJJJJJ
JJJJJJJJJJJAIJXAJJJJJJJJJJJJJJJJAHJAJJJAHAJJJJJJ
JJJJJJJJJJJAIJXAJJJJJJJJJJJJJJJJAHAJJJJAHAJJJJJJ
JJJJJJJJJJJAIXXAJJJJJJJJJJJJJJJJAHAJJJJAHAJJJJJJ
```

#### pic_bureaucrat_zoom (112 x 72)

Legend: the picture palette (2.3).

```
XJXJXJXJXJXJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJXJXJXJXJXJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXXJXJXJXJXJXXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXXJX
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJXJXJXJXJXJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJXJXJXJXJXJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJAAAAAAJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJAAQQQQQQAJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXXJXJXJXJXJXXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJAQQSSSSSSQAAXJXJXJXXJJJJJJJJJJJXJJJ
XJJJJJJAAAAAAAAAAAAAAAAAAAAAAJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJAQSSSSSSSSSQQAJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJABBBBBBBBBBBBBBBBBBBBBBAJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJAQSSSSSSSSSSSTAJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJABBBBBBBBBBBBBBBBBBBBBKAJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJXAQSSSSSSSSSSSSQAJJJJJXJJJJJJJJJJJXJJJ
XJJJJJABBBBBBBBBBBBBBBBBBBBBKAJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJAQSSSSSSSSSSSSSTAJJJJJXJJJJJJJJJJJXJJJ
XJJJJJABKKKKKKKKKKKKKKKKKKKKKAJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJAQSSSSSSSSSSSSSSQAJJJJXJJJJJJJJJJJXJJJ
XXJXJXAAAAAAAAAAAAAAAAAAAAAAAJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXXJXJXJXJXJXXJAQSSSSSSSSSSSSSSTAJJJJXJJJJJJJJJJJXJJJ
XJJJJABBBBBBBBBBBBBBBBBBBBBBBAJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJAQSSSSSSSSSSSSSSTAJJJJXJJJJJJJJJJJXJJJ
XJJJJABBBBBBBBBBBBBBBBBBBBBBKAJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJAQSSSSSSSSSSSSSSTAJJJJXJJJJJJJJJJJXJJJ
XJJJJABBBBBBBBBBBBBBBBBBBBBBKAJJJJJJXJJJJJJJJJJJXJXJXJXJXJXJXJJJJJJJJJJJXJJAQSSSSSSSSSSSSTAJJJJJXJJJJJJJJJJJXJXJ
XJJJJABKKKKKKKKKKKKKKKKKKKKKKAJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJAQSSSSSSSSSSSSTAJJJJJXJJJJJJJJJJAAAJJ
XJJJJJAAAAAAAAAAAAAAAAAAAAAAAAJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJAQSSSSSSSSSSTAJJJJJJXJJJJJJJJJABBBAJ
XJJJJJJABBBBBBBBBBBBBBBBBBBBBBAJJJJJXXJXJXJXJXJXXJJJJJJJJJJJXJJJJJJJJJJJXJJJAQTSSSSSSSSTAJJJJJJJXXJXJXJXJXABKLAJ
XJJJJJJABBBBBBBBBBBBBBBBBBBBBKAJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJAAQTSSSSTTAJJJJJJJJXJJJJJJJJJABKLAJ
XJJJJJJABBBBBBBBBBBBBBBBBBBBBKAJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJAAAQTTTAAJJJJJJJJJXJJJJJJJJABKKLAJ
XJJJJJJABKKKKKKKKKKKKKKKKKKKKKAJXJXJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJAHIAAAAJAJXJXJXJXJXJJJJJJJJABKKLAJ
XJJJJJJAAAAAAAAAAAAAAAAAAAAAAAJJAAAAAAAAAAAAAAAAAAAAAAAJJJJJXJJJJJJJJJJJXJJJJJAHIIIIIJAJJJJJJJJJXJJJJJJJJABKLAJJ
XJJJJJABBBBBBBBBBBBBBBBBBBBBBAJABBBBBBBBBBBBBBBBBBBBBBBAJJJJXJJJJJJJJJJJXJJJJJAHIIIIIJAJJJJJJJJJXJJJJJJJABKKLAJJ
XJJJJJABBBBBBBBBBBBBBBBBBBBBKAJABBBBBBBBBBBBBBBBBBBBBBKAJJJJXJJJJJJJJJJJXXJXJXAHIIIIIJAJJJJJJJJJXJJJJJJJABKKLAJJ
XJJJJJABBBBBBBBBBBBBBBBBBBBBKAJABBBBBBBBBBBBBBBBBBBBBBKAJJJJXJJJJJJJJJJJXJJJJJAHIIIIIJAJJJJJJJJJXJJJJJJJABKKLAJJ
XJJJJJABKKKKKKKKKKKKKKKKKKKKKAJABKKKKKKKKKKKKKKKKKKKKKKAJJJJXJJJJJJJJJJJXJJJJJAHIIIIIJAJJJJJJJJJXJJJJJJJABKLAJJJ
XJXJXJAAAAAAAAAAAAAAAAAAAAAAAJJJAAAAAAAAAAAAAAAAAAAAAAAAJJJJXJXJXJXJXJXJXJJJJJAHIIIIIJAJJJJJJJJJXJJJJJJABKKLAJJJ
XJJJJABBBBBBBBBBBBBBBBBBBBBBBAJJABBBBBBBBBBBBBBBBBBBBBBBAJJJXJJJJJJJJJJJXJJJJJAHIIIIIJAJJJJJJJJJXJJJJJJABKKLAJJJ
XJJJJABBBBBBBBBBBBBBBBBBBBBBKAJJABBBBBBBBBBBBBBBBBBBBBBKAJJJXJJJJJJJJJJJXJJJJJAHIIIIIJAJJJJJJJJJXJJJJJJABKLAXJJJ
XJJJJABBBBBBBBBBBBBBBBBBBBBBKAJJABBBBBBBBBBBBBBBBBBBBBBKAXJXXJJJJJJJJJJJXJJJJJAHIIIIIJAJJJJJJJJJXJJJJJABKKLAXXJX
XJJJJABKKKKKKKKKKKKKKKKKKKKKKAJJABKKKKKKKKKKKKKKKKKKKKKKAJJJXJJJJJJJJJJJXJJJJJAHIIIIIJAJJJJJJJJJXJJJJJABKKLAXJJJ
XJJJJJAAAAAAAAAAAAAAAAAAAAAAAAJAAAAAAAAAAAAAAAAAAAAAAAAAJJJJXJJJJJJJJJJJXAAAAAAHJJJJJJAAAAAJJJJJXJJJJJABKKLAXJJJ
XJJJJJJABBBBBBBBBBBBBBBBBBBBBBABBBBBBBBBBBBBBBBBBBBBBBAJJJJJXJJJJJJJJJJJAIIIIIIAAAAAAAIIIIIAJJJJXJXJXABKKLAJXJJJ
XJJJJJJABBBBBBBBBBBBBBBBBBBBBKABBBBBBBBBBBBBBBBBBBBBBKAJJJJJXJJJJJJJJJJJAIJJJJJJJJJJJJJJJJXAJJJJXJJJJABKKLAJXJJJ
XJJJJJJABBBBBBBBBBBBBBBBBBBBBKABBBBBBBBBBBBBBBBBBBBBBKAJJJJJXJJJJJJJJJJJAIJJJJJJJJJJJJJJJJXAJJJJXJJJJABKKLAJXJJJ
XJJJJJJABKKKKKKKKKKKKKKKKKKKKKABKKKKKKKKKKKKKKKKKKKKKKAJJJJJXJJJJJJJJJJJAIJJJJJJJJJJJJJJJJXAJXJXXJJJJABKLAJJXJJJ
XJJJJJJAAAAAAAAAAAAAAAAAAAAAAAJAAAAAAAAAAAAAAAAAAAAAAAAJJJJJXJJJJJJJJJJJAIJJJJJJJJJJJJJJJJXAJJJJXJJJABKKLAJJXJJJ
XJJJJJABBBBBBBBBBBBBBBBBBBBBBAJABBBBBBBBBBBBBBBBBBBBBBBAJJJJXJJJJJJJJJJJAIJJJJJJJJJJJJJJJJXAJJJJXJJJABKKLAJJXJJJ
XJJJJJABBBBBBBBBBBBBBBBBBBBBKAJABBBBBBBBBBBBBBBBBBBBBBKAJJJJXJJJJJJJJJJJAIJJJJJJJJJJJJJJJJXAJJJJXJJJABKKLAJJXJJJ
XJJJJJABBBBBBBBBBBBBBBBBBBBBKAJABBBBBBBBBBBBBBBBBBBBBBKAJJJJXJJJJJJJJJJJAIJJJJJJJJJJJJJJJJXAJJJJXJJABKKLAJJJXJJJ
XJJJJJABKKKKKKKKKKKKKKKKKKKKKAJABKKKKKKKKKKKKKKKKKKKKKKAJJJJXJJJJJJJJJJJAIJJJJJJJJJJJJJJJJXAJJJJXJJABKKLAJJJXJJJ
XXJXJXAAAAAAAAAAAAAAAAAAAAAAAJJJAAAAAAAAAAAAAAAAAAAAAAAAJJJJXXJXJXJXJXJAAIJJJJJJJJJJJJJJJJXAAAAJXAAAAAAAAJJJXJJJ
XJJJJABBBBBBBBBBBBBBBBBBBBBBBAJJABBBBBBBBBBBBBBBBBBBBBBBAJJJXJJJJJJJAAAQAIXXXXXXXXXXXXXXXXXAQQQAALLLLLLLLAJJXJJJ
XJJJJABBBBBBBBBBBBBBBBBBBBBBKAJJABBBBBBBBBBBBBBBBBBBBBBKAJJJXJJJJJJAQQQSSAAAAAAAAAAAAAAAAAASSSSQALMMMMMMXAJJXJJJ
XJJJJABBBBBBBBBBBBBBBBBBBBBBKAJJABBBBBBBBBBBBBBBBBBBBBBKAJXJXJJJJJAQSSSSSSSSSSSSSSSSSSSSSSSSSSSSALMMMMMMXAJJXJXJ
XJJJJABKKKKKKKKKKKKKKKKKKKKKKAJJABKKKKKKKKKKKKKKKKKKKKKKAJJJXJJJJAQSSSSSSSSSSSSSSSSSSSSSSSSSSSSSALMMMMMMXAJJXJJJ
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQSSSSSSSSSSSSSSSSSSSSSSSSSSSSSALMMMMMMXAAAAAAA
HHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHAAAAAAAAAAASSSSSSSSSSSSSSSSSSSSSSSSSSALXXXXXXXAHHHHHH
HIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIAAAAAAAAAAAABBBBBBBBBBBASSSSSSSSSSSSSSSSSSSSSSSSSSAAAAAAAAIIIIIIJ
HIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIABBBBBBBBBBBBBBBBBBBBBBKASSSSSSSSSSSSSSSSSSSSSSSSTTAAIIIIIIIIIIIIJ
HIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIABBBBBBBBBBBBBBBBBBBBBBKAQTTTSSSSSSSSSSSSSSSSTTTTAAIIIIIIIIIIIIIIJ
HIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIABBBMMMMMMMMMMBBBABBBBBKAAAAAQTTTTTTTTTTTTTTTAAAAIIIIIIIIIIIIIIIIJ
JIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIABBBBBBBBBBBBBAAQAAABBKAIJIIAAAAAAAAAAAAAAAAIIIIIJIIIIIJIIIIIJIIJ
JIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIABBBBBBBBBBBBAQQSQQQABKAIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIJ
JIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIABBMMMMMMMMMMQSSSSSTABBBAJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIJ
JIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIABBBBBBBBBBBAQSSSSSSQABKAJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIJ
JIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIABBBBBBBBBBBAQSSSSSSTABKAJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIJ
JIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIABBMMMMMMMMMMQSSSSSSTABKAJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIJ
JIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIABBBBBBBBBBAQSSSSSTABBKAJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIJ
JIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIABBBBBBBBBBBAQTTTTABBBKAJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIJ
JIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIABBBBBBBBBBBBAAAAAKKKKKBAIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIJ
JIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIABKKKKKKKKKKKAAAAAAAAAAAJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIJ
JIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJAAAAAAAAAAAAIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIJ
JIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIJ
JIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIJ
JIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIJ
JIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIIIIJIIJ
JJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJ
```

#### pic_bureaucrat_table (48 x 28)

Legend: the picture palette (2.3).

```
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
JJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJAAAAAJJJJJJJJJJ
JJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJAQQQQQAJJJJJJJJJ
JJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJAQSSSTAJJJJJJJJJ
JJJAAAAAAAAAJJJJJJJJJJJJJJJJJJJAQSSSSSQAJJJJJJJJ
JJABBBBBBBBBAJJJJJJJJJJJJJJJJJJAQSSSSSTAJJJJJJJJ
JJAAAAAAAAAAJJJJJJJJJJJJJJJJJJJAQSSSSSTAJJJJJJJJ
JABBBBBBBBBBAJJJJJJJJJJJJJJJJJJJAQTSTTAJJJJJJJJJ
JABKKKKKKKKKAJJJJJJJJJJJJJJJJJJJJAAQAAJJJJJJJJJJ
JJAAAAAAAAAAAAAAAAAAAAAJJJJJJJJJJAHAAJJJJJJJJJJJ
JJABBBBBBBBBABBBBBBBBBBAJJJJJJJJJAHJAJJJJJJJJJJJ
JJABKKKKKKKKABKKKKKKKKKAJJJJJJJJJAHJAJJJJJJJJJJJ
JJJAAAAAAAAAAAAAAAAAAAAJJJJJJJJAAAHJAAAJJJJJJJJJ
JJABBBBBBBBBAABBBBBBBBBAJJJJJJAIIIAAIIIAJJJJJJJJ
JJABKKKKKKKKAABKKKKKKKKAJJJJJJAIJJJJJJXAJJJJJJJJ
JJAAAAAAAAAAJJAAAAAAAAAAJJJJJJAIJJJJJJXAJJJJJJJJ
JABBBBBBBBBBAABBBBBBBBBBAJJJJAAIXXXXXXXAAAJJJJJJ
JABKKKKKKKKKAABKKKKKKKKKAJJJAQQAAAAAAAAQQQAJJJJJ
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAASSSSSSSSSSSSQAAAAA
HHHHHHHHHHHHHHHHHHHHAAAABBBBBBATSSSSSSSTTTAHHHHH
HIIIIIIIIIIIIIIIIIIABBBBBBBBBKAAQTTTTTTAAAIIIIIJ
HIIIIIIIIIIIIIIIIIIABBBBBBQQBKAIAAAAAAAIIIIIIIIJ
HIIIIIIIIIIIIIIIIIIIABBBBBQSQKAIIIIIIIIIIIIIIIIJ
HIIIIIIIIIIIIIIIIIIIABBBBBQTKKBAIIIIIIIIIIIIIIIJ
HIIIIIIIIIIIIIIIIIIIABKKKKAAAAAIIIIIIIIIIIIIIIIJ
HIIIIIIIIIIIIIIIIIIIIAAAAAIIIIIIIIIIIIIIIIIIIIIJ
HJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJ
```

#### pic_thief_zoom (112 x 72)

Legend: the picture palette (2.3).

```
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXAAAAAAAAAAXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXAAAMMMMMMMMMMAAAXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXAAMMMMMMMMMMMMMMMMAAXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXXMXAAMMMMMMMMMMMMMMMMMMMMAAXXMXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXXMAMMMMMMMMMMMMMMMMMMMMMMMMAXMXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXXAMMMMMMMMMMMMMMMMMMMMMMMMMMAMXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXAMMMMMMMMMMMMMMMMMMMMMMMMMMMMAXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXAMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMAXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXAMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMAXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXAMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMAXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXAMMMMMMMMMMMMMMAAAAAAAAMMMMMMMMMMMMMMAXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXAMMMMMMMMMMMMAAHHHHHHHHAAMMMMMMMMMMMXAXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXAMMMMMMMMMMMAAHHHHHHHHHHHHAAMMMMMMMMMMMAXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXAMMMMMMMMMMAAHHHHHHHHHHHHHHHHAAMMMMMMMMMMAXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXAMMMMMMMMMAHHHHHHHHHHHHHHHHHHHHAMMMMMMMMXAXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXAMMMMMMMMMAHHHHHHHHHHHHHHHHHHHHHHAMMMMMMMMMAXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXAMMMMMMMMAHHHHHHHHHHHHHHHHHHHHHHHHAMMMMMMMXAXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXAMMMMMMMMAHHHHHHHHHHHHHHHHHHHHHHHIAMMMMMMMXAXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXAMMMMMMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAMMMMMMMAXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXAMMMMMAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAMMMMMXAXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXAMMMMMAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAMMMMMXAXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXAMMMMMAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAMMMMMXAXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXAMMMMMAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAMMMMMXAXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXAMMMMMAXXXXXXXBBBBXXXXXXXXXBBBBXXXXXXXAMMMMMXAXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXAMMMMMAXXXXXXXBBABXXXXXXXXXBBABXXXXXXXAMMMMMXAXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXAMMMMMAXXXXXXXBBBBXXXXXXXXXBBBBXXXXXXXAMMMMMXAXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXAMMMMMAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAAMMMMXAXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXAMMMMMAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAAMMMMXAXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXAMMMMMAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAAMMMMXAXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXAMMMMMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAIAMMMMXAXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXAMMMMMAHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHIAMMMMXAXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXAMMMMMMAHHHHHHHHHHHHHHHHHHHHHHHHHHHHHIAMMMMMXAXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXAMMMMMAHHHHHHHHHHHHHHHHHHHHHHHHHHHHHIAMMMMXAXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXAMMMMMAHHHHHHHHHHHHHHHHHHHHHHHHHHHHHIAMMMMXAXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXAMMMMMAHHHHHHHHHHHHHHHHHHHHHHHHHHHHHIAMMMMXAXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXAMMMMMAHHHHHHHHHHHHHHHHHHHHHHHHHHHIAMMMMXAXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXAMMMMMAHHHHHHHHHHHHHHHHHHHHHHHHHHHIAMMMMXAXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXAMMMMMAHHHHHHHHHHHHHHHHHHHHHHHHHIAMMMMXAXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXAMMMMMAHHHHHHHHHHHHHHHHHHHHHHHHHIAMMMMXAXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXAMMMMMAHHHAAAAAAAAAAAAAAAAAAHHIAMMMMXAXXXXXXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXXAAAAXAAAAMAAAAAAHHHHHHHHHHHHHHHHHHAAAAAMAAAAXAAAAXXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXAHHHHAHHHHAHHHHAHIIIIIIIIIIIIIIIIIIAHHHHAHHHHAHHHHAXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXAHHHIAHHHIAHHHIAIIIIIIIIIIIIIIIIIIIAHHHIAHHHIAHHHIAXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXAHHHIAHHHIAHHHIAIIIIIIIIIIIIIIIIIIIAHHHIAHHHIAHHHIAXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXAHHHIAHHHIAHHHIAIIIIIIIIIIIIIIIIIIIAHHHIAHHHIAHHHIAXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXAHHHIAHHHIAHHHIAIIIIIIIIIIIIIIIIIIIAHHHIAHHHIAHHHIAXXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXMXAHHHIAHHHIAHHHIAIIIIIIIIIIIIIIIIIIIAHHHIAHHHIAHHHIAAXXMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXXAAAHIIIAHIIIAHIIIAIIIIIIIIIIIIIIIIIIIAHIIIAHIIIAHIIIAHAAMXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXXAHHIAAAAIAAAAIAAAAIIIIIIIIIIIIIIIIIIIIIAAAAIAAAAIAAAAIIHHAXXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXXAHIIIIIIIIIIIIIIIIIIIIIIIIIIIAAIIIIIIIIIIIIIIIIIIIIIIIIIIIHAXXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXXAHIIIIIIIIIIIIIIIIIIIIIIIIIAAANNAAAIIIIIIIIIIIIIIIIIIIIIIIIIHAXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXAHIIIIIIIIIIIIIIIIIIIIIIIIIANNNOONNNAIIIIIIIIIIIIIIIIIIIIIIIIIHAXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXXAHIIIIIIIIIIIIIIIIIIIIIIIIANOOOOOOOONAIIIIIIIIIIIIIIIIIIIIIIIIJAXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXAHIIIIIIIIIIIIIIIIIIIIIIIIANOOOOOOOOOONAIIIIIIIIIIIIIIIIIIIIIIIIHAXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXXAHIIIIIIIIIIIIIIIIIIIIIIIANOOOOOOOOOOOONAIIIIIIIIIIIIIIIIIIIIIIIJAXXXXXXXXXMXXXAAXXXXXXXX
MXXXXXXXXXXXXXMXXXXXXXAHIIIIIIIIIIIIIIIIIIIIIIIIANOOOOOOOOOOOOPAIIIIIIIIIIIIIIIIIIIIIIIIHAXXXXXXXXMAAANNAAAXXXXX
MXXXXXXXXXXXXXMXXXXXXXAHIIIIIIIIIIIIIIIIIIIIIIIANOOOOOOOOOOOOOONAIIIIIIIIIIIIIIIIIIIIIIIJAXXXXXXXXANNNOONNNAXXXX
MXXXXXXXXXXXXXMXXXXXXXAHIIIIIIIIIIIIIIIIIIIIIIIANOOOOOOOOOOOOOOPAIIIIIIIIIIIIIIIIIIIIIIIJAXXXXXXXANOOOOOOOONAXXX
MXXXXXXXXXXXXXMXXXXXXAHIIJIIIIJIIIIJIIIIJIIIIJIANOOOOOOOOOOOOOOPAJIIIIJIIIIJIIIIJIIIIJIIIHAXXXXXXANOOOOOOOOPAXXX
MXXXXXXXAAAAAAMXXXXXXAHIJIIIIJIIIIJIIIIJIIIIJIIANOOOOOOOOOOOOOOPAIIIIJIIIIJIIIIJIIIIJIIIIJAXXXXXXANOOOOOOOOPAXXX
MXXXXXXANNNNNNAAXXXXXAHJIIIIJIIIIJIIIIJIIIIJIIIANOOOOOOOOOOOOOOPAIIIJIIIIJIIIIJIIIIJIIIIJJAXXXAAAAANPPPPPPPAXXXX
MXXXXXANOOOOOONNAXXXXXAHIIIJIIIIJIIIIJIIIIJIIIIJANOOOOOOOOOOOOPAIIIJIIIIJIIIIJIIIIJIIIIJJAXXAANNNNAAAAAAAAAXXXXX
MXXXXANOOOOOOOOPAXXAAXAHIIJIIIIJIIIIJIIIIJIIIIJIANOOOOOOOOOOOOPAIIJIIIIJIIIIJIIIIJIIIIJIJAXANNOOOONNAXXXXXXXXXXX
MXXXXANOOOOOOOOPAAANNAAAIJIIIIJIIIIJIIIIJIIIIJIIIANOOOOOOOOOOPAIIJIIIIJIIIIJIIIIJIIIIJIIJAANOOOOOOOONAXXXXXXXXXX
MXXXXXANPOOOOPPANNNOONNNAIIIIJIIIIJIIIIJIIIIJIIIIJANOOOOOOOOPAIIJIIIIJIIIIJIIIIJIIIIJIIIJAANOOOOOOOOPAXXXXXXXXXX
MXXXXXXAANPPPAANOOOOOOOONAIIJIIIIJIIIIJIIIIJIIIIJIIANPPPPPPPAIIJIIIIJIIIIJIIIIJIIIIJIIIJAXXANOOOOOOOPAXXXXXXXXXX
MXXXXXXXXAAAAXANOOOOOOOOPAIJIIIIJIIIIJIIIIJIIIIJIIIIAAAAAAAAIIJIIIIJIIIIJIIIIJIIIIJIIIIJAXXXANPPPPPPAXXXXXXXXXXX
MXXXXXXXXXXXXXMANOOOOOOOPAJIIIIJIIIIJIIIIJIIIIJIIIIJIIIIJIIIIJIIIIJIIIIJIIIIJIIIIJIIIIJAXXXXXAAAAAAAXXXXXXXXXXXX
MXXXXXXXXXXXXXMXANPPPPPPAAHIIIJIIIIJIIIIJIIIIJIIIIJIIIIJIIIIJIIIIJIIIIJIIIIJIIIIJIIIIJAXXXXXXXXXXXMXXXXXXXXXXXXX
MXXXXXXXXXXXXXMXXAAAAAAAXAHJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJAXXXXXXXXXXXMXXXXXXXXXXXXX
```

#### pic_thief_table (48 x 28)

Legend: the picture palette (2.3).

```
XXXXXXXXXXXXXXXXXXXXXAAAAAAXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXAAMMMMMMAAXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXAMMMMMMMMMMAXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXAMMMMMMMMMMMMAXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXAMMMMMAAAAMMMMMAXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXAMMMMAAHHHHAAMMMMAXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXAMMMMAHHHHHHHHAMMMMAXXXXXXXXXXXXXX
XXXXXXXXXXXXXXAMMAAAAAAAAAAAAAMMXAXXXXXXXXXXXXXX
XXXXXXXXXXXXXXAMAXXXXXXXXXXXXXAMXAXXXXXXXXXXXXXX
XXXXXXXXXXXXXAMMAXXXBAXXXBAXXXAMMMAXXXXXXXXXXXXX
XXXXXXXXXXXXXAMMAXXXXXXXXXXXXXAAMXAXXXXXXXXXXXXX
XXXXXXXXXXXXXAMMAXXXXXXXXXXXXXAAMXAXXXXXXXXXXXXX
XXXXXXXXXXXXXXAMAAAAAAAAAAAAAAIAXAXXXXXXXXXXXXXX
XXXXXXXXXXXXXXAMMAHHHHHHHHHHHIAMXAXXXXXXXXXXXXXX
XXXXXXXXXXXXXXAMMAHHHHHHHHHHHIAMXAXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXAMAHHAAAAAAAAHIAXAXXXXXXXXXXXXXXX
XXXXXXXXXXXXXHHHHHHAHHHHHHHHHHHHHHXXXXXXXXXXXXXX
XXXXXXXXXXXXXHIHIHIHIIIIIIIIHIHIHIXXXXXXXXXXXXXX
XXXXXXXXXXXXAHIHIHIIIIIIIIIIHIHIHIAAXXXXXXXXXXXX
XXXXXXXXXXXAHHIIIIIIIIIIIIIIIIIIIIHHAXXXXXXXXXXX
XXXXXXXXXXAHIIIIIIIIIIAAAAIIIIIIIIIIHAXXXXXXXXXX
XXXXXXXXXAHIIIIIIIIIIANNNNAIIIIIIIIIIHAXXXAAAAXX
XXXXXXXXXAHIIIIIIIIIANOOOONAIIIIIIIIIJAXXANNNNAX
XXXAAAAXXAHIIIIIIIIIANOOOOPAIIIIIIIIIJAXAANOOONA
XXANNNNAAAHIIIIIIIIIANOOOOPAIIIIIIIIIJAANANPPPAX
XANPOOANNNAIIIIIIIIIIANPPPAIIIIIIIIIIJANOOAAAAXX
XXAANANOOONAIIIIIIIIIIAAAAIIIIIIIIIIIJANPPPAXXXX
XXXXAAANPPPAJJJJJJJJJJJJJJJJJJJJJJJJJAXAAAAXXXXX
```

#### pic_spy_zoom (112 x 72)

Legend: the picture palette (2.3).

```
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAAAAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XJJJJJJJJJJJJJJJXJJJJJJJJJJJJJJJXJJJJJJJJJJJJJJJAAAAAAKKKKAAAAAAXJJJJJJJJJJJJJJJXJJJJJJJJJJJJJJJXJJJJJJJJJJJJJJJ
XJJJJJJJJJJJJJJJXJJJJJJJJJJJJJJJXJJJJJJJJJJJJAAAKKKKKKLLLLKKKKKKAAAJJJJJJJJJJJJJXJJJJJJJJJJJJJJJXJJJJJJJJJJJJJJJ
XJJJJJJJJJJJJJJJXJJJJJJJJJJJJJJJXJJJJJJJJJAAAKKKLLLLLLLLLLLLLLLLKKKAAAJJJJJJJJJJXJJJJJJJJJJJJJJJXJJJJJJJJJJJJJJJ
XJJJJJJJJJJJJJJJXJJJJJJJJJJJJJJJXJJJJJJJAAKKKLLLLLLLLLLLLLLLLLLLLLLKKKAAJJJJJJJJXJJJJJJJJJJJJJJJXJJJJJJJJJJJJJJJ
XJJJJJJJJJJJJJJJXJJJJJJJJJJJJJJJXJJJJJAAKKLLLLLLLLLLLLAAAALLLLLLLLLLLLKKAAJJJJJJXJJJJJJJJJJJJJJJXJJJJJJJJJJJJJJJ
XJJJJJJJJJJJJJJJXJJJJJJJJJJJJJJJXJJJJAKKLLLLLLLLAAAAAAWWWXAAAAAALLLLLLLLKKAJJJJJXJJJJJJJJJJJJJJJXJJJJJJJJJJJJJJJ
XJJJJJJJJJJJJJJJXJJJJJJJJJJJJJJJXJJJAKLLLLLLLAAAWWWWWWWWWWWWWWWXAAALLLLLLLKAJJJJXJJJJJJJJJJJJJJJXJJJJJJJJJJJJJJJ
XJJJJJJJJJJJJJJJXJJJJJJJJJJJJJJJXJAAKLLLLLLAAWWWWWWWWWWWWWWWWWWWWWXAALLLLLLKAAJJXJJJJJJJJJJJJJJJXJJJJJJJJJJJJJJJ
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAKKLLLLLAAWWWWWWWWWWWWWWWWWWWWWWWWWXAALLLLLKKAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
JJJJJJJJXJJJJJJJJJJJJJJJXJJJJJJJAKLLLLLLAWWWWWWWWWWWWWWWWWWWWWWWWWWWWWXALLLLLLKAJJJJJJJJXJJJJJJJJJJJJJJJXJJJJJJJ
JJJJJJJJXJJJJJJJJJJJJJJJXJJJJJJAKLLLLLLAWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWXALLLLLLKAJJJJJJJXJJJJJJJJJJJJJJJXJJJJJJJ
JJJJJJJJXJJJJJJJJJJJJJJJXJJJJJAKLLLLLAAWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWXAALLLLLKAJJJJJJXJJJJJJJJJJJJJJJXJJJJJJJ
JJJJJJJJXJJJJJJJJJJJJJJJXJJJJAKLLLLLAWWWWWWWWWWWWWWBWWWWWWWWWWWWWWWWWWWWWWXALLLLLKAJJJJJXJJJJJJJJJJJJJJJXJJJJJJJ
JJJJJJJJXJJJJJJJJJJJJJJJXJJJJAKLLLLAWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWXALLLLMAJJJJJXJJJJJJJJJJJJJJJXJJJJJJJ
JJJJJJJJXJJJJJJJJJJJJJJJXJJJAKLLLLAWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWNNWWWWWWWWXALLLLKAJJJJXJJJJJJJJJJJJJJJXJJJJJJJ
JJJJJJJJXJJJJJJJJJJJJJJJXJJAKLLLLAWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWNNOWWWWWWWWWXALLLLKAJJJXJJJJJJJJJJJJJJJXJJJJJJJ
JJJJJJJJXJJJJJJJJJJJJJJJXJJAKLLLLAWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWNNOWWWWWWWWWWXALLLLMAJJJXJJJJJJJJJJJJJJJXJJJJJJJ
XXXXXXXXXXXXXXXXXXXXXXXXXXAKLLLLAWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWNNNOWWWWWWWWWWWXALLLLKAXXXXXXXXXXXXXXXXXXXXXXXXXX
XJJJJJJJJJJJJJJJXJJJJJJJJJAKLLLAWWWWWWWBWWWWWWWWWWWWWWWWWWWWWWWNNNOWWWWWWWWWWWWXALLLMAJJJJJJJJJJXJJJJJJJJJJJJJJJ
XJJJJJJJJJJJJJJJXJJJJJJJJAKLLLLAWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWNNNNNWWWWWWWWWWWXALLLLKAJJJJJJJJJXJJJJJJJJJJJJJJJ
XJJJJJJJJJJJJJJJXJJJJJJJJAKLLLAWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWNNNNOWWWWWWWWWWWWXALLLMAJJJJJJJJJXJJJJJJJJJJJJJJJ
XJJJJJJJJJJJJJJJXJJJJJJJAKLLLLAWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWNNNNNNWWWWWWWWWWWXALLLLKAJJJJJJJJXJJJJJJJJJJJJJJJ
XJJJJJJJJJJJJJJJXJJJJJJJAKLLLAWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWNNNNNNNWWWWWWWWWWWXALLLMAJJJJJJJJXJJJJJJJJJJJJJJJ
XJJJJJJJJJJJJJJJXJJJJJJAKLLLLAWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWNNNNNNNNNWWNWWWWWWXALLLLKAJJJJJJJXJJJJJJJJJJJJJJJ
XJJJJJJJJJJJJJJJXJJJJJJAKLLLAWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWNNNNNNNNNNWWWWWWWWXALLLMAJJJJJJJXJJJJJJJJJJJJJJJ
XJJJJJJJJJJJJJJJXJJJJJJAKLLLAWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWNONNNNNOWWWWWWWWWXALLLMAJJJJJJJXJJJJJJJJJJJJJJJ
XXXXXXXXXXXXXXXXXXXXXXXAKLLLAWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWNOOOOWWWWWWWWWWXALLLMAXXXXXXXXXXXXXXXXXXXXXXX
JJJJJJJJXJJJJJJJJJJJJJAKLLLLAWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWXALLLLKAJJJJJJJJJJJJJJXJJJJJJJ
JJJJJJJJXJJJJJJJJJJJJJAKLLLAWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWXALLLMAJJJJJJJJJJJJJJXJJJJJJJ
JJJJJJJJXJJJJJJJJJJJJJAKLLLAWWWWWWWWWWWWWWWWWWWWWWWWWWWWWWAAAAAAAAWWWWWWWWWWWWWWWWWXALLLMAJJJJJJJJJJJJJJXJJJJJJJ
JJJJJJJJXJJJJJJJJJJJJJAKLLLAWWWWWWWWWWWWWWWWWWWWWWWWWWWWAANNNNNNNNAWWWWWWWWWWWWWWWWXALLLMAJJJJJJJJJJJJJJXJJJJJJJ
JJJJJJJJXJJJJJJJJJJJJJAKLLLAWWWWWWWWWWWWWWWWWWWWWWWWWWWANNOOOOOOOONAWWWWWWWWWWWWWWWXALLLMAJJJJJJJJJJJJJJXJJJJJJJ
JJJJJJJJXJJJJJJJJJJJJJAKLLLAWWWWWWWWWWWWWWWWWWWWWWWWWWANOOOOOOOOOOONAWWWWWWWWWWWWWWXALLLMAJJJJJJJJJJJJJJXJJJJJJJ
JJJJJJJJXJJJJJJJJJJJJJAKLLLAWWWWWWWWWWWWWWWWWWWWWWWWWANOOOVVVVVVVOOONAWWWWWWWWWWWWWXALLLMAJJJJJJJJJJJJJJXJJJJJJJ
JJJJJJJJXJJJJJJJJJJJJJAKLLLAWWWWWWWWWWWWWWWWWWWWWWWWWANOOVVVVVVVVVOOONAWWWWWWWWWWWWXALLLMAJJJJJJJJJJJJJJXJJJJJJJ
XXXXXXXXXXXXXXXXXXXXXXAKLLLAWWWWWWWWWWWWWWWWWWWWWWWWANOOVVVVVVVVVVVOOPAWWWWWWWWWWWWXALLLMAXXXXXXXXXXXXXXXXXXXXXX
XJJJJJJJJJJJJJJJXJJJJJAKLLLAWWWWWWBWWWWWWWWWWWWWWWWAANOOVVVBUVVVVVVOOPAWWWWWWWWWWWWXALLLMAJJJJJJXJJJJJJJJJJJJJJJ
XJJJJJJJJJJJJJJJXJJJJJAKLLLAWWWWWWWWWWWWWWWWWWWWWAANANOOVVVUVVVVVVVOOONAWWWWWWWWWWWXALLLMAJJJJJJXJJJJJJJJJJJJJJJ
XJJJJJJJJJJJJJJJXJJJJJAKLLLAXWWWWWWWWWWWWWWWWWWAANNOANOOVVVVVVVVVVVVOOPAWWWWWWWWWWWXALLLMAJJJJJJXJJJJJJJJJJJJJJJ
XJJJJJJJJJJJJJJJXJJJJJAKLLLLAWWWWWWWWWWWWWWWWWANNOOOANOOVVVVVVVVVVVVOOPAWWWWWWWWWWXALLLLMAJJJJJJXJJJJJJJJJJJJJJJ
XJJJJJJJJJJJJJJJXJJJJJJAKLLLAWWWWWWWWWWWWWWWAANOOOOOANOOVVVVVVVVVVVOOPAWWWWWWWWWWWXALLLMAJJJJJJJXJJJJJJJJJJJJJJJ
XJJJJJJJJJJJJJJJXJJJJJJAKLLLAWWWWWWWWWWWWWAANNOOOOOOANOOVVVVVVVVVVVOOPAWWWWWWWWWWWXALLLMAJJJJJJJXJJJJJJJJJJJJJJJ
XJJJJJJJJJJJJJJJXJJJJJJAKLLLAXWWWWWWWWWWWANNOOOOOOOOANOOOVVVVVVVVVOOOPAWWWWWWWWWWWXALLLMAJJJJJJJXJJJJJJJJJJJJJJJ
XJJJJJJJJJJJJJJJXJJJJJJAKLLLLAWWWWWWWWWAANOOOOOOOOOOOANOOOVVVVVVVOOOPAWWWWBWWWWWWXALLLLMAJJJJJJJXJJJJJJJJJJJJJJJ
XXXXXXXXXXXXXXXXXXXXXXXXAKLLLAXWWWWWWAANNOOOOOOOOOOOOOANOOOOOVVOOOOPAWWWWWWWWWWWWXALLLMAXXXXXXXXXXXXXXXXXXXXXXXX
JJJJJJJJXJJJJJJJJJJJJJJJAKLLLLAWWWWAAAAAOOOOOOOOOOOOOOOANOOOOOOOOOPAWWWWWWWWWWWWXALLLLMAXJJJJJJJJJJJJJJJXJJJJJJJ
JJJJJJJJXJJJJJJJJJJJJJJJXAKLLLAXWWAAQQQQAAOOOOOOOOOOOOOOANPPOOOPPPAWWWWWWWWWWWWWXALLLMAJXJJJJJJJJJJJJJJJXJJJJJJJ
JJJJJJJJXJJJJJJJJJJJJJJJXAKLLLLAAAQQRRRRQQAOOOOOOOOOOOOOOAAANPPAAAWWWWWWWWWWWWWXALLLLMAJXJJJJJJJJJJJJJJJXJJJJJJJ
JJJJJJJJXJJJJJJJJJJJJJJJXAKLLLLAAQRRRRRRRRQAOOOOOOOOOOOOPPAAAAAWWWWWWWWWWWWWWWWXALLLLMAJXJJJJJJJJJJJJJJJXJJJJJJJ
JJJJJJJJXJJJJJJJJJJJJJJJXJAKLLAQQRRRRRRRRRJAOOOOOOOOOOPPAAWWWWWWWWWWWWWWWWWWWWXALLLLMAJJXJJJJJJJJJJJJJJJXJJJJJJJ
JJJJJJJJXJJJJJJJJJJJJJJJXJJAKAQRRRRRRRRRRRRQAOOOOOOOOPAAWWWWWWWWWWWWWWWWWWWWWXALLLLMAJJJXJJJJJJJJJJJJJJJXJJJJJJJ
JJJJJJJJXJJJJJJJJJJJJJJJXJJAAQRRRRRRRRRRRRRJAOOOOOOPPAWWWWWWWWWWWWWWWWWWWWWWWXALLLLMAJJJXJJJJJJJJJJJJJJJXJJJJJJJ
JJJJJJJJXJJJJJJJJJJJJJJJXJAAAQRRRRRRRRRRRRRJAOOOOPPAAWWWWWWWWWWWWWWWWWWWWWWWXALLLLMAJJJJXJJJJJJJJJJJJJJJXJJJJJJJ
XXXXXXXXXXXXXXXXXXXXXXXXAAHHAQRRRRRRRRRRRRRJAOOPPAAWWWWWWWWWWWWWWWWWWWWWWWWXALLLLMAXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XJJJJJJJJJJJJJJJXJJJJJJAHHIIAQRRRRRRRRRRRRRJAOPAAWWWWWWWWWWWWWWWWWWWWWWWWWXALLLLLMAJJJJJJJJJJJJJXJJJJJJJJJJJJJJJ
XJJJJJJJJJJJJJJJXJJJJAAHIIIIAQRRRRRRRRRRRRJAPPAWWWWWWWWWWWWWWWWWWWWWWWWWXXALLLLLMAJJJJJJJJJJJJJJXJJJJJJJJJJJJJJJ
XJJJJJJJJJJJJJJJXJJAAHHIIIIIAQRRRRRRRRRRRJAPAAWWWWWWWWWWWWWWWWWWWWWWWWWXAALLLLLMAJJJJJJJJJJJJJJJXJJJJJJJJJJJJJJJ
XJJJJJJJJJJJJJJJXJAHHIIIIIIIIAQRRRRRRRRJJAAAWWWWWWWWWWWWWWWWWWWWWWWWWXXALLLLLLMAXJJJJJJJJJJJJJJJXJJJJJJJJJJJJJJJ
XJJJJJJJJJJJJJJJAAHIIIIIIIIIIAQRRRRRRRJAAAAXXWWWWWWWWWWWWWWWWWWWWWWXXAALLLLLLMAJXJJJJJJJJJJJJJJJXJJJJJJJJJJJJJJJ
XJJJJJJJJJJJJJAAHHIIIIIIIIIIIIAQJJJJJJAAALLAAXXXWWWWWWWWWWWWWWWWXXXAALLLLLLMMAJJXJJJJJJJJJJJJJJJXJJJJJJJJJJJJJJJ
XJJJJJJJJJJJAAHHIIIIIIIIIIIIIIIAAAAAAAALLLLLLAAAXXXXXWWWWWWXXXXXAAALLLLLLLMAAJJJXJJJJJJJJJJJJJJJXJJJJJJJJJJJJJJJ
XJJJJJJJJJJAHHIIIIIIIIIIIIIIIIIJAAJJJAKMLLLLLLLLAAAAAXXXXXXAAAAALLLLLLLLMMAJJJJJXJJJJJJJJJJJJJJJXJJJJJJJJJJJJJJJ
XXXXXXXXXXAHIIIIIIIIIIIIIIIIIJJAXXXXXXAAKMLLLLLLLLLLLAAAAAALLLLLLLLLLLMMAAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
JJJJJJJJXAHIIIIIIIIIIIIIIIIJJAAJJJJJJJJJAAKMLLLLLLLLLLLLLLLLLLLLLLLLMMAAXJJJJJJJJJJJJJJJXJJJJJJJJJJJJJJJXJJJJJJJ
JJJJJJJJAHIIIIIIIIIIIIIIIJJAAJJJJJJJJJJJXJAAKMMLLLLLLLLLLLLLLLLLLMMMAAJJXJJJJJJJJJJJJJJJXJJJJJJJJJJJJJJJXJJJJJJJ
JJJJJJJJAHIIIIIIIIIIIIIIJAAJJJJJJJJJJJJJXJJJAAAKMMMMMLLLLLLMMMMMMAAAJJJJXJJJJJJJJJJJJJJJXJJJJJJJJJJJJJJJXJJJJJJJ
JJJJJJJAHIIIIIIIIIIIIIJJAJJJJJJJJJJJJJJJXJJJJJJAAAAAAKMMMMMAAAAAAJJJJJJJXJJJJJJJJJJJJJJJXJJJJJJJJJJJJJJJXJJJJJJJ
JJJJJJJJAHIIIIIIIIIIJJAAXJJJJJJJJJJJJJJJXJJJJJJJJJJJJAAAAAAJJJJJJJJJJJJJXJJJJJJJJJJJJJJJXJJJJJJJJJJJJJJJXJJJJJJJ
JJJJJJJJAHIIIIIIIIIJAAJJXJJJJJJJJJJJJJJJXJJJJJJJJJJJJJJJXJJJJJJJJJJJJJJJXJJJJJJJJJJJJJJJXJJJJJJJJJJJJJJJXJJJJJJJ
JJJJJJJJAHIIIIIIIJJAJJJJXJJJJJJJJJJJJJJJXJJJJJJJJJJJJJJJXJJJJJJJJJJJJJJJXJJJJJJJJJJJJJJJXJJJJJJJJJJJJJJJXJJJJJJJ
JJJJJJJJXAHJJJJJJAAJJJJJXJJJJJJJJJJJJJJJXJJJJJJJJJJJJJJJXJJJJJJJJJJJJJJJXJJJJJJJJJJJJJJJXJJJJJJJJJJJJJJJXJJJJJJJ
```

#### pic_spy_table (48 x 28)

Legend: the picture palette (2.3).

```
JJJJJJJJJJJJJJJJJJJAAAAAAAAAAJJJJJJJJJJJJJJJJJJJ
JJJJJJJJJJJJJJJJJAAKKKKKKKKKKAAJJJJJJJJJJJJJJJJJ
JJJJJJJJJJJJJJJJAKKLAAAAAAAALKKAJJJJJJJJJJJJJJJJ
JJJJJJJJJJJJJJJAKLAAWWWWWWWXAALKAJJJJJJJJJJJJJJJ
JJJJJJJJJJJJJJAKLAWWWWWWWWWWWXALKAJJJJJJJJJJJJJJ
JJJJJJJJJJJJJAKLAWWWWWBWWWWWWWXALKAJJJJJJJJJJJJJ
JJJJJJJJJJJJAKLAWWWWWWWWWWWNNWWXALKAJJJJJJJJJJJJ
JJJJJJJJJJJJAKAWWBWWWWWWWWWNWWWWXAMAJJJJJJJJJJJJ
JJJJJJJJJJJAKAWWWWWWWWWWWWWNNWWWWXAKAJJJJJJJJJJJ
JJJJJJJJJJJAKAWWWWWWWWWWWWWNNNWWWXAMAJJJJJJJJJJJ
JJJJJJJJJJAKLAWWWWWWWWWWWWWWNOWWWXALKAJJJJJJJJJJ
JJJJJJJJJJAKAWWWWWWWWWWWAAAAWWWWWWXAMAJJJJJJJJJJ
JJJJJJJJJJAKAWWWWWWWWWWANNNNAWWWWWXAMAJJJJJJJJJJ
JJJJJJJJJJAKAWWWWWWWWWANOOVONAWWWWXAMAJJJJJJJJJJ
JJJJJJJJJJAKAWWBWWWWWAANOBVVONAWWWXAMAJJJJJJJJJJ
JJJJJJJJJJAKAXWWWWWAANANVVVVOPAWWWXAMAJJJJJJJJJJ
JJJJJJJJJJAKLAWWWAANNOANOVVVOPAWWXALMAJJJJJJJJJJ
JJJJJJJJJJJAKAWAANNOOOOANOOOPAWBWXAMAJJJJJJJJJJJ
JJJJJJJJJJJAKAANNOOOOOOOANPPAWWWWXAMAJJJJJJJJJJJ
JJJJJJJJJJJJANNOOOOOOOPPAAAAWWWWXAMAJJJJJJJJJJJJ
JJJJJJJJJJJAANOOOOOOOPAAWWWWWWWXALMAJJJJJJJJJJJJ
JJJJJJJJJAAHANOOOOOPPAWWWWWWWWXALMAJJJJJJJJJJJJJ
JJJJJJJAAHHIANOOOPPAAWWWWWWWXXALMAJJJJJJJJJJJJJJ
JJJJJAAHHIIIIANPPAAAXXXXXXXXAALMAJJJJJJJJJJJJJJJ
JJJJAHHIIIIIJAAAAKMLAAAAAAAALMMAJJJJJJJJJJJJJJJJ
JJJAHIIIIIJJAJJJJAAKMMMMMMMMMAAJJJJJJJJJJJJJJJJJ
JJJAHIIIJJAAJJJJJJJAAAAAAAAAAJJJJJJJJJJJJJJJJJJJ
JJJAHJJJAAJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJ
```

#### pic_mine_zoom (112 x 72)

Legend: the picture palette (2.3).

```
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAAKACCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAAKKLKAACCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAAAKKLLLLKKAACCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCAKAAAAACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAAKKKLLLLLLLLKKACCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCAKLKKKKKAAAACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAAAKKLLLLLLLLLLLLLKAACCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCAKLLLLLLLKKKKAAAACCCCCCCCCCCCCCCCCCCCCCCCCCCCAAKKKLLLLLLLLLLLLLLLLKKACCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCAAKLLLLLLLLLLLLKKKKAAAAACCCCCCCCCCCCCCCCCCCCAAAKKLLLLLLLLLLLLLLLLLLLLLKAACCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCAKKLLLLLLLLLLLLLLLLLKKKKKAAAACCCCCCCCCCCCCCAAKKKLLLLLLLLLLLLLLLLLLLLLLLLMKAACCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLLLLLLLLLLLLKKKKAAAAACCCCCCAAAKKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLKKACCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLKKKKKAAAAAAKKKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLKAACCCCCCCCCCCCCCC
CCCCCCCCCCCCCCAAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLKKKKKKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMKKACCCCCCCCCCCCCC
CCCCCCCCCCCCCAKKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMLLLKAACCCCCCCCCCCC
CCCCCCCCCCCCAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMLLLLLKMAACCCCCCCCCC
CCCCCCCCCCAAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMLLLLLLMLKKACCCCCCCCC
CCCCCCCCCAKKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMLLLLLLMLLLLKAACCCCCCC
CCCCCCCCAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMLLLLLLMKACCCCCC
CCCCCCCAKLLLLAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAALLLLLLLLLLLLLLLLLLLLLLMLLLLLLMLLKAACCCC
CCCCCAAKLLLLAHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHALLLLLLLLLLLLLLLLLLLLMLLLLLLMLLLLKKAACC
CCCCAKKLLLLLAHIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIJALLLLLLLLLLLLLLLLLLLMLLLLLLMLLLLLLMKKAC
CCCAKLLLLLLLAHIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIJALLLLLLLLLLLLLLLLLLMLLLLLLMLLLLLLMLLLKA
CCAKLLLLLLLLAHIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIJALLLLLLLLLLLLLLLLLMLLLLLLMLLLLLLMLLLLLK
AAKLLLLLLLLLAHIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIJALLLLLLLLLLLLLLLLMLLLLLLMLLLLLLMLLLLLLM
KKLLLLLLLLLLAHIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIJALLLLLLLLLLLLLLLLLLLLLLMLLLLLLMLLLLLLMM
KLLLLLLLLLLLAHJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJALLLLLLLLLLLLLLLLLLLLLMLLLLLLMLLLLLLMLM
KLLLLLLLLLLLLAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAALLLLLLLLLLLLLLLLLLLLLMLLLLLLMLLLLLLMLLM
KLLLLLLLLLLLLLLAHIIIIIJAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAHIIIIIJALLLLLLLLLLLLLLLLLLLLLLLMLLLLLLMLLLLLLMLLLM
KLLLLLLLLLLLLLLAHIIIIIJAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAHIIIIIJALLLLLLLLLLLLLLLLLLLLLLMLLXXXXXXXXXXXMLLLLM
KLLLLLLLLLLLLLLAHIIIIIJAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAHIIIIIJALLLLLLLLLLLLLLLLLLLLLMLLLXXXXXXXXXXXLLLLLM
KLLLLLLLLLLLLLLAHIIIIIJAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAHIIIIAAAAALLLLLLLLLLLLLLLLLLMLLLLANNNNNNNNOALLLLLM
KLLLLLLLLLLLLLLAHIIIIIJAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAHIIAANNNNNALLLLLLLLLLLLLLLLLLLLLLANNNNNNNNOALLLLMM
KLLLLLLLLLLLLLLAHIIIIIJAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAAXXXXAHIANNOOOOONALLLLLLLLLLLLLLLLLLLLLANNNNNNNNOALLLMLM
KLLLLLLLLLLLLLLAHIIIIIJAXXXXXXXXXXXXXXXXXXXXXXXXXXXXXAAQQAAXXAHIANOOOOOOONALLLLLAAAALLLLLLLLLLMANNNNNNNNOALLMLLM
KLLLLLLLLLLLLLLAHIIIIIJAXXXXXXXXXXXXXXXXXXXXXXXXXXXXAQQRRQQAXAHIANOOOOOOOPALLLAAQQQQALLLLLLLLMLANNNNNNNNOALMLLLM
KLLLLLLLLLLLLLLAHIIIIIJAXXXXXXXXXXXXXXXXXXXXXXXXXXXAQRRRRRRQAAAANOOOOOOOOPALLAQQRRRRQALLLLLLMLLANNNNNNNNOAMLLLLM
KLLLLLLLLLLLLLLAHIIIIIJAXXXXXXXXXXXXXXXXXXXXXXXXXXAQRRRRRRRAANNNAAOOOOOOOPAAAAQRRRRRRQALLLLMLLLANNNNNNNNOALLLLLM
KLLLLLLLLLLLLLLAHIIIIIJAXXXXXXXXXXXXXXXXXXXXXXXXXXAQRRRRRRANNOOONNAOOOOOOAQQQQAARRRRRJALLLMLLLLANNNNNNNNOALLLLLM
KLLLLLLLLLLLLLLAHIIIIIJAXXXXXXXXXXXXXXXXXXXXXXXXXXAQRRRRRRANOOOOOONAOOOOAQRRRRQQARRRRRQALLLLLLLANNNNNNNNOALLLLMM
KLLLLLLLLLLLLLLAHIIIIIJAXXXXXXXXXXXXXXXXXXXXXXXXXXAQRRRRRANOOOOOOOPAPOPAQRRRRRRJARRRRRJALLLLLLLANNNNNNNNOALLLMLM
KLLLLLLLLLLLLLLAHIIIIIJAXXXXXXXXXXXXXXXXXXXXXXXXXXAQRRRRRANOOOOOOOONANAQRRRRRRRRQARRRRJALLLLLLMANOOOOOOOOALLMLLM
KLLLLLLLLLLLLLLAHIIIIIJAXXXXXXXXXXXXXXXXXXXXXXXXXXXAQRRRRANOOOOOOOOPAAAQRRRRRRRRJARRRJALLLLLLMLLAAAAAAAAALLMLLLM
KLLLLLLLLLLLLLLAHIIIIIJAXXXXXXXXXXXXXXXXXXXXXXXAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAMLLLLLLMLJLLLLMLLLLM
KLLLLLLLLLLLLLLAHIIIIIJAXXXXXXXXXXXXXXXXXXXXXXALLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLALLLLLMLLJLLLMLLLLLM
KLLLLLLLLLLLLLLAHIIIIIJAXXXXXXXXXXXXXXXXXXXXXXXALMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMXALLLLLMLLLJLLMLLLLLLM
KLLLLLLLLLLLLLLAHIIIIIJAXXXXXXXXXXXXXXXXXXXXXXXALMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMXALLLLMLLLLJLMLLLLLLMM
KLLLMLLLLLLMLLLAHIIIIIJAXXXXXXXXXXXXXXXXXXXXXXXALMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMXALLLLMLLLLLJMLLLLLLMLM
KLLMLLLLLLMLLLLAHIIIIIJAXXXXXXXXXXXXXXXXXXXXXXXXALMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMXALLLMLLLLLLJLLLLLLMLLM
KLMLLLLLLMLLLLLAHIIIIIJAXXXXXXXXXXXXXXXXXXXXXXXXALMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMXALLMLLLLLLMJLLLLLMLLLM
KMLLLLLLMLLLLLLAHIIIIIJAXXXXXXXXXXXXXXXXXXXXXXXXXALMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMXALLMLLLLLLMLJLLLLMLLLLM
MLLLLLLMLLLLLLMAHIIIIIJAXXXXXXXXXXXXXXXXXXXXXXXXXALMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMXALMLLLLLLMLLJLLLMLLLLLM
KLLLLLMLLLLLLMLAHIIIIIJAXXXXXXXXXXXXXXXXXXXXXXXXXALMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMXALMLLLLLLMLLLJLLMLLLLLLM
KLLLLMLLLLLLMLLAHIIIIIJAXXXXXXXXXXXXXXXXXXXXXXXXXXALMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMMXAMLLLLLLMLLLLJLMLLLLLLMM
KLLLMLLLLLLMLLLAHIIIIIJAXXXXXXXXXXXXXXXXXXXXXXXXXXALMMMAAAAAAMMMMMMMMMMMMMMMMMAAAAAAMMMXALLLLLLMLLLLLJMLLLLLLMLM
KLLMLLLLLLMLLLLAHIIIIIJAXXXXXXXXXXXXXXXXXXXXXXXXXXXALMALLLLLLAMMMMMMMMMMMMMMMALLLLLLAMXALLLLLLMLLLLLLJLLLLLLMLLM
KLMLLLLLLMLLLLLAHIIIIIJAXXXXXXXXXXXXXXXXXXXXXXXXXXXALALMMMMMMLAMMMMMMMMMMMMMALMMMMMMLAXALLLLLMLLLLLLMJLLLLLMLLLM
KMLLLLLLMLLLLLLAHIIIIIJAXXXXXXXXXXXXXXXXXXXXXXXXXXXALALMMMMMMMLAXXXXXXXXXXXALMMMMMMMXAALLLLLMLLLLLLMLJLLLLMLLLLM
MLLLLLLMLLLLLLMAHIIIIIJAXXXXXXXXXXXXXXXXXXXXXXXXXXXXALMMMMMMMMXAAAAAAAAAAAAALMMMMMMMMLALLLLMLLLLLLMLLJLLLMLLLLLM
KLLLLLMLLLLLLMLAHIIIIIJAXXXXXXXXXXXXXXXXXXXXXXXXXXXXALMMMMKMMMXAIIIIJALLLLLALMMMKMMMMXALLLMLLLLLLMLLLJLLMLLLLLLM
KLLLLMLLLLLLMLLAHIIIIIJAXXXXXXXXXXXXXXXXXXXXXXXXXXXXALMMMMMMMMXAIIIIJALLLLLALMMMMMMMMXALLMLLLLLLMLLLLJLMLLLLLLMM
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAALMMMMMMMXAAAAAAAAAAAAALMMMMMMMXAAAAAAAAAAAAAAAAJAAAAAAAAAA
IIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIALMMMMMMXAIIIIIIIIIIIIIALMMMMMMXAIIIIIIIIIIIIIIIJIIIIIIIIII
LLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLALXMMXXALLLLLLLLLLLLLLLALXMMXXALLLLLLLLLLLLLLLLLLLLLLLLLLL
LLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLAALXAALLLLLLLLLLLLLLLLLAALXAALLLLLLLLLLLLLLLLLLLLLLLLLLLL
IJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJAAJJJJJJJJJJJJJJJJJJJJJAAJJJJJJJJJJJJJJJJJJJJJJJJJJJJJX
IJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJX
IJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJX
IJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJX
IJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJX
IJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJX
IJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJX
IJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJX
IXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
```

#### pic_mine_table (48 x 28)

Legend: the picture palette (2.3).

```
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAAAACCCCCCCCCCCC
CCCCCCCCCAAAAACCCCCCCCCCCCCCCAAAKKKKAACCCCCCCCCC
CCCCCCCCAKKKKKAAAAACCCCCCCCAAKKKLLLLKKAACCCCCCCC
CCCCCCAAKLLLLLKKKKKAAAAAAAAKKLLLLLLLLLKKAACCCCCC
CCCCCAKKLLLLLLLLLLLKKKKKKKKLLLLLLLLLLLLLKKAACCCC
CCCAAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLKKAACC
CCAKKAAAAAAAAAAAAAAAAAAAAAAAAAALLLLLLLLLLLLLKKAC
CAKLAHHHHHHHHHHHHHHHHHHHHHHHHHHALLLLLLLLLLLLLLKA
AKLLAHIIIIIIIIIIIIIIIIIIIIIIIIJALLLLLLLLLLLLLLLK
KLLLAHJJJJJJJJJJJJJJJJJJJJJJJJJALLLLLLLLLLLLLLLM
KLLLLAAAAAAAAAAAAAAAAAAAAAAAAAALLLLLLLLLLXXXXXLM
KLLLLLAHIJAXXXXXXXXXXXXAAAHIANNALLLLLLLLANNNNALM
KLLLLLAHIJAXXXXXXXXXXXAQQAHANOONAAAAALLLANNNOALM
KLLLLLAHIJAXXXXXXXXXXAQRRAAAAOOAAAQQQALLANNNOALM
KLLLLLAHIJAXXXXXXXXXXAQRANNNNAAQQQARJALLANOOOALM
KLLLLLAHIJAXXXXXXXXXAAAAAAAAAAAAAAAAAAALLAAAALLM
KLLLLLAHIJAXXXXXXXXALLLLLLLLLLLLLLLLLLLALLLJLLLM
KLLLLLAHIJAXXXXXXXXXALMMMMMMMMMMMMMMMMXALLLJLLLM
KLLLLLAHIJAXXXXXXXXXALMMMMMMMMMMMMMMMXALLLLJLLLM
KLLLLLAHIJAXXXXXXXXXXALMAAMMMMMMMMAMMXALLLLJLLLM
KLLLLLAHIJAXXXXXXXXXXALALLAMMMMMMALAMXALLLLJLLLM
KLLLLLAHIJAXXXXXXXXXXAALMMLAXXXXALMLAALLLLLJLLLM
AAAAAAAAAAAAAAAAAAAAAAALKMXAAAAAALKMLAAAAAAJAAAA
IIIIIIIIIIIIIIIIIIIIIIALXXXAIIIIALXXAIIIIIIJIIII
LLLLLLLLLLLLLLLLLLLLLLLAAAALLLLLLAAALLLLLLLJLLLL
IJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJX
IJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJX
IXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
```

#### pic_moneylender_zoom (112 x 72)

Legend: the picture palette (2.3).

```
XJXJXJXJXJXJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJXJXJXJXJXJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXXJXJXJXJXJXXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXXJX
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJXJXJXJXJXJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJXJXJXJXJXJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJAAJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXXJXJXJXJXJXXJJAAANNAAJJXJJJJJJJJJJJXJJJJJJAAAAJXJJJJJJJJJJJXXJXJXJXJXJXXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJANNNOONNAJXJJJJJJJJJJJXJAAAAANNNNAXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXANOOOOOOONAXJJJJJJJJAAAAANNNNNOOOPAXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJXJXJXJXJXJXJJJJJJJJJJJXANOOOOOOOPAXJJJJAAAANNNNNOOOOOOPKKAXJXJXJXJXJXJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXANOOOOOOOPAAAAAANNNNOOOOOOPPPPPAKKJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXANOOOOOOOONANNNNOOOOOOPPPPAAAAAKJJKXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XXJXJXJXJXJXXJJJJJJJJJJJXJJJJJJJJJJJXANOOOOOOOPAOOOOOOPPPPPAAAAXJXJXKXJKXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJAAAANOOOOOOOPAOPPPPPAAAAAJXJJJJJJKJJJJKJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJAAAAANNNNANOOOOOPAPPAAAAAJJJJJJXJJJJJJKJJJJKJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXAAAANNNNNOOOOOANPPPPAAAAJXJXJXJXJXJXJJJJJKJJJJJKJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJXJ
XJJJJJJJJJJJXJJJJJJJAAAAANNNNOOOOOOPPPPPAAAAAAJJXJJJJJJJJJJJXJJJJJKJJJJJXKJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJAAAAANNNNNOOOOOOPPPPAAAAAANOOPAJJXJJJJJJJJJJJXJJJJJKJJJJJXKJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJANNNNNOOOOOOPPPPPAAAAJXXJXANOOPAJXXJJJJJJJJJJJXJJJJKJJJJJJXJKJJJJJJJJJXJJJJJJJJJJJXXJXJXJXJXJXXJJJ
XJJJJJJJJJJJXANOOOOOOPPPPPAAAAAJJJJJXJJJANOOPAJJXJJJJJJJJJJJXJJJJKJJJJJJXJKJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXANOKPPPPAAAAAJJJJJJJJJJXJJJANOOPAJJXJJJJJJJJJJJXJJJKJJJJJJJXJKJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJAKKAAAAJJJXJXJXJXJXJXJXJJJANOOPAJJXJJJJJJJJJJJXJJJKJJJJJJJXJJKJJJJJJJJXJXJXJXJXJXJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJKAKJJJJJJXJJJJJJJJJJJXJJJANOOPAJJXJJJJJJJJJJJXJJJKJJJJJJJXJJKJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJKJJKJJJJJJXJJJJJJJJJJJXJJJANOOPAJJXJJJJJJJJJJJXJJKJJJJJJJJXJJJKJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXXKXJKJXJXJXXJJJJJJJJJJJXJJJANOOPAJJXJJJJJJJJJJJXJJKJJJAAAAAXXJXKXJXJXJXXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJKJJJKJJJJJXJJJJJJJJJJJXJJJANOOPAJJXJJJJJJJJJJJXJKJJAAQQQQQAAJJJKJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXKJJJJKJJJJJXJJJJJJJJJJJXJJJANOOPAJJXJJJJJJJJJJJXJKJAQQRRRRRQQAJJKJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJXJXJXJXJXJXKJJJJJKJJJJXJJJJJJJJJJJXJJJANOOPAJJXJJJJJJJJJJJXKXAQRRRRRRRRRQAJKJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJKJJJJJJKJJJJXJJJJJJJJJJJXJJJANOOPAJJXJJJJJJJJJJJXKAQRRRRRRRRRRJAJJKJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJKJJJJJJKJJJJXJJJJJJJJJJJXJJJANOOPAJJXJJJJJJJJJJJXKJAQRRRRRRRRRJAJJKJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJKAAAAAAAJKJJJXJJJJJJJJJJJXJJJANOOPAJJXXJXJXJXJXJXKJJAQJRRRRRRRJJAJJJKJJJJXJJJJJJJJJJJXJJJJJJJJJJJXXJX
XJJJJJJJJJJANNNNNNNAAJJJXJJJJJJJJJJJXJJJANOOPAJJXJJJJJJJJAAAAAAAAAQJJJJJJAAAAAAAAAJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJANOOOOOOONNAJJXJJJJJJJJJJJXJJJANOOPAJJXJJJJJJJABBBBBBBBBAAAAAAABBBBBBBBBAJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJANOOOOOOOOOPAKJXJJJJJJJJJJJXJXJANOOPAXJXJJJJJJJJABKKKKKKKKKKKKKKKKKKKKKLAJJXJJJJJJJJJJJXJXJXJXJXJXJXJJJ
XJJJJJJJJANOOOOOOOOOONAJXJJJJJJJJJJJXJJJANOOPAJJXJJJJJJJJJABKKKKKKKKKKKKKKKKKKKLAJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJAAANOOOOOOOOOPAAJXJJJJJJJJJJJXJJJANOOPAJJXJJJJJJJJJABKKKKKKKKKKKKKKKKKKLAJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJAANNNANPOOOOOOPPANAAXJXJXJXJXJXXJJJANOOPAJJXJJJJJJJJJJABKKKKKKKKKKKKKKKKKAAAAAAAAAAAAAAAAAAAAAAAAAAAAAJXJJJ
XJJJANNOOOOAANPPPPPAAOONNAJJJJJJJJJJXJJJANOOPAJJXJJJJJJJJJJJABLLLLLLLLLLLLLLLAQQQQQQQQQQQQQQQQQQQQQQQQQQQQQAXJJJ
XJJANOOOOOOOOAAAAAAOOOOOONAJJJJJJJJJXJJJANOOPAJJXJJJJJJJJJJJXAAAAAAAAAAAAAAAAAQSSSSSSSSSSSSSSSSSSSSSSSSSSSTAXJJJ
XJJANOOOOOOOOANOOOOOOOOOOPAJJJJJJJJJXJJJANOOPAJJXJJJJJJJJJJJXJJJJJJJJJJJXJXJXAQSAAAAAAAAAAAAAAAAAAAAAAAAASTAXJJJ
XJJANOOOOOOOOANOOOOOOOOOOPAJJJJJJJJJXJJJANOOPAJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJAQABBBBBBBBBBBBBBBBBBBBBBBBBATAXJJJ
XJJJANPOOOOOOPANPOOOOOOPPAJJJJJJJJJJXJJJANOOPAJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJAQABBBBBBBBBBBBBBBBSBBBBBBBKATAXJJJ
XXJAAAANPPPPPAAAANPPPPPAAAAAAJJJJJJJXJJJANOOPAJJXJJJJJJJJJJJXXJXJXJXJXJXXJJJJAQABBBMMMMMMMMMMMMMSMMMMMMMKATAXJJJ
XJABBBBAAAAAABBBBAAAAAABBBBBBAJJJJJJXJJJANOOPAJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJAQABBBBBBBBBBBBBBBBSBBBBBBBKATAXJJJ
XJABKKKKKKKKKKKKKKKKKKKKKKKLAJJJJJJJXJJJANOOPAJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJAQABBBBBBBBBBBBBBBBSBBBBBBBKATAXJJJ
XJJABKKKKKKKKKKKKKKKKKKKKKLAJJJJJJJJXJJJANOOPAJJXJXJXJXJXJXJXJJJJJJJJJJJXJJJJAQABBBBBBBBBBBBBBBBSBBBBBBBKATAXJXJ
XJJJABKKKKKKKKKKKKKKKKKKKLAJJJJJJJJJXJJJANOOPAJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJAQABBBMMMMMMMMMMMMMSMMMMMMMKATAXJJJ
XJJJJABKKKKKKKKKKKKKKKKKLAJJJJJJJJJJXJJJANOOPAJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJAQABBBBBBBBBBBBBBBBSBBBBBBBKATAXJJJ
XJJJJJABKKKKKKKKKKKKKKKLAJJJJJJJJJJJXXJXANOOPAJXXJJJJJJJJJJJXJJJJJJJJJJJXJJJJAQABBBBBBBBBBBBBBBBSBBBBBBBKATAXJJJ
XJJJJJJABLLLLLLLLLLLLLLLAJJJJJJJJJJJXJJJANOOPAJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJAQABBBMMMMMMMMMMMMMSMMMMMMMKATAXJJJ
XJJJJJJJAAAAAAAAAAAAAAAAXJJJJJJJJJJJXAAAAAAAAAAAXJJJJJJJJJJJXJJJJJJJJJJJXJJJJAQABBBBBBBBBBBBBBBBSBBBBBBBKATAXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJXJXJXJXJAAANNNNNNNNNNNAAAJJJJJJJJJXJJJJJJJJJJJXJJJJAQABBBBBBBBBBBBBBBBSBBBBBBBKATAXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJANNNOOOOOOOOOOONNNAJJJJJJJJXJJJJJJJJJJJXJJJJAQABBBMMMMMMMMMMMMMSMMMMMMMKATAXJJJ
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAANOOOOOOOOOOOOOOOOONAAAAAAAAAAAAAAAAAAAAAAAAAAQABKKKKKKKKKKKKKKKSKKKKKKKKATAAAAA
HHHHHHHHHHHHHHHHHHHHHHHHHHHHHHHANOOOOOOOOOOOOOOOOOOONAHHHHHHHHHHHHHHHHHHHHHHHAQSAAAAAAAAAAAAAAAAAAAAAAAAASTAHHHH
HIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIANOOOOOOOOOOOOOOOOOPAIIIIIIIIIIIIIIIIIIIIIIIIAQSSSSSSSSSSSSSSSSSSSSSSSSSSSTAIIIJ
HIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIANPPOOOOOOOOOOOOPPAIIIIIIIIIIIIIIIIIIIIIIIIIAQTTTTTTTTTTTTTTTTTTTTTTTTTTTTAIIIJ
HIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIAAANPPPPPPPPPPPAAIIIIIIIIIIIIIIIIIIIIIIIIIIIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAIIIIJ
HIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIAAAAAAAAAAAAIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIJ
HIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIJ
HIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIJ
HIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIJ
HIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIJ
HIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIJ
HIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIJ
HIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIJ
HIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIJ
HIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIJ
HJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJ
```

#### pic_moneylender_table (48 x 28)

Legend: the picture palette (2.3).

```
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
JJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJ
JJJJJJJJJJJJJJJJJAAAJJJJJJAAAAJJJJJJJJJJJJJJJJJJ
JJJJJJJJJJJJJJJJANNNAAAAAANNNNKJJJJJJJJJJJJJJJJJ
JJJJJJJJJJJJJJJANOOPANNNNNPPAKKJJJJJJJJJJJJJJJJJ
JJJJJJJJJJJAAAAANPOPAPPAAAAAJKJKJJJJJJJJJJJJJJJJ
JJJJJJAAAAANNNNNAANAAAAJJJJJKJJKJJJJJJJJJJJJJJJJ
JJJJJANNNNNPPAAAAAAAJJJJJJJJKJJJKJJJJJJJJJJJJJJJ
JJJJJANKAAAAAJJJANPAJJJJJJJKJJJJKJJJJJJJJJJJJJJJ
JJJJJJKKJJJJJJJJANPAJJJJJJJKAAAAJKJJJJJJJJJJJJJJ
JJJJJJKJKJJJJJJJANPAJJJJJJKAQQQQAKJJJJJJJJJJJJJJ
JJJJJAAAKJJJJJJJANPAJJJJAAAQRRRJAAAJJJJJJJJJJJJJ
JJJJANNNAKJJJJJJANPAJJJABBBAQJJABBBAJJJJJJJJJJJJ
JJAANOOONAJJJJJJANPAJJJJABKKAAAKKAAAAAAAAAAAAAJJ
JANNANPPPAAJJJJJANPAJJJJJABLLLLLAQQQQQQQQQQQQQAJ
JANOOAAAAONAJJJJANPAJJJJJJAAAAAAAQBBBBBBBBBBBTAJ
JANPPPANPPPAJJJJANPAJJJJJJJJJJJJAQBBBBBBBBBBKTAJ
JAAAAABAAAABAJJJANPAJJJJJJJJJJJJAQBBBBBBBBBBKTAJ
JABLLLLLLLLAJJJJANPAJJJJJJJJJJJJAQBBBBBBBBBBKTAJ
JJAAAAAAAAAJJJJAAAAAAAJJJJJJJJJJAQBBBBBBBBBBKTAJ
AAAAAAAAAAAAAAANNNNNNNAAAAAAAAAAAQBKKKKKKKKKKTAA
HHHHHHHHHHHHHANPOOOOOPNAHHHHHHHHAQTTTTTTTTTTTTAH
HIIIIIIIIIIIIIAANPPPPAAIIIIIIIIIIAAAAAAAAAAAAAIJ
HIIIIIIIIIIIIIIIAAAAAIIIIIIIIIIIIIIIIIIIIIIIIIIJ
HIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIJ
HIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIJ
HJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJ
```

#### pic_festival_zoom (112 x 72)

Legend: the picture palette (2.3).

```
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
AAAAAAAAAAACCCCCCCCCCCCCCCCCCCCCCCCCCAAAAACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAAAAAAAAAA
AQQQQQQQQACCCCCCCCCCCCCCCCCCCCCCCCCCANNNNNACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAUUUUUUUUA
AQSSSSSSTAAAAAAAAAAAACCCCCCCCCCCCCCANOOOOONACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAAAAAAAAAAAUVVVVVVWA
CAQSSSSTACAUUUUUUUUAAAAAAAAAAAAACCANOOOOOOPACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAAAAAAAAAAAAQQQQQQQQACAUVVVVWAC
CAQSSSSTACCAUVVVVVWAANNNNNNNNNAAAAAAAAAAAAONACCCCCCCCCCCCCCCCCCCCCCCCCCAAAAAAAAAAANNNNNNNNNAAQSSSSSTACCAUVVVVWAC
CCAQSSTACCCAUVVVVWACCANOOOOOPACAQQQQQQQQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAUUUUUUUUACANOOOOOPACCAQSSSSTACCCAUVVWACC
CCAQSSTACCCCAUVVVWACCANOOOOOPACAQSSSSSTAOAUUUUUUUUAANNNNNNNNAAQQQQQQQQACAUVVVVVWACANOOOOOPACCAQSSSTACCCCAUVVWACC
CCCAQSTACCCCAUVVVWACCCANOOOPACCAQSSSSSTAOAUVVVVVWACANOOOOOOPACAQSSSSSTACAUVVVVVWACCANOOOPACCCAQSSSTACCCCAUVWACCC
CCCAQTACCCCCAUVVWACCCCANOOOPACCCAQSSSTAOOPAUVVVVWACCANOOOOPACCAQSSSSTACCCAUVVVWACCCANOOOPACCCCAQSSTACCCCCAUWACCC
CCCAQTACCCCCCAUVWACCCCANOOPACCCCAQSSSTAPPAAUVVVWACCCANOOOOPACCCAQSSSTACCCAUVVVWACCCCANOOPACCCCAQSTACCCCCCAUWACCC
CCCCAACCCCCCCAUWACCCCCCANOPACCCCCAQSSTAAACCAUVVWACCCCANOOPACCCCAQSSTACCCCAUVVWACCCCCANOPACCCCCCAQTACCCCCCCAACCCC
CCCCCCCCCCCCCCAUACCCCCCANOPACCCCCAQSTAIJACCAUVVWACCCCANOOPACCCCAQSSTACCCCCAUVWACCCCCANOPACCCCCCAQACCCCCCCCCCCCCC
CCCCCCCCCCCCCCCACCCCCCCCANACCCCCCAQSTAIJASCAUVWACCCCCCANPACCCCCCAQSTACCCCCAUVWACCCCCCANACCCCCCCCACCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCANACCCCCCCAQAIIJASSCAUWACCCCCCANPACCCCCCAQTACCCCCCCAUACCCCCCCANACCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCACCCCCCCCAQAIIJACSCAUACCCCCCCANPACCCCCCCAQACCCCCCCAUACCCCCCCCACCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCSSAHIIJAOSSCACCCCCCCCCAACCCCCCCCCACCCCCCCCCACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCSCAHIIJAOCSSCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCSSCAHIIJAOOCSCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCSSCVAHIIJACOCSSCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCSCCVAHIIJACOCCSCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCSSCCVAHIIJACOCCSSCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCSSCCVVAHIIJACOOCCSSCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCSCCCVCAHIIJACCOCCCSCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCSSCCCVCAHIIJACCOCCCSSCCCCCCCCCCCCCCCCCCCAAACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCSCCCVVCAHIIJACCOOCCCSCCCCCCCCCCCCCCCCCCABBBACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAAACCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCSSCCCVCCAHIIJACCCOCCCSSCCCCCCCCCCCCCCCCABBBBBACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCABBBACC
CCCCCCCCCCCCCCCCCCCCCCCCCCSSCCCCVCCAHIIJACCCOCCCCSSCCCCCCCCCCCCCCABBBBBKACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCABBBBBAC
CCCCCCCCCCCCCCCCCCCCCCCCCCSCCCCVVCCAHIIJACCCOOCCCCSCCCCCCCCCCCCCCCABBBBKACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCABBBBKAC
CCCCCCCCCCCCCCCCCCCCCCCCCSSCCCCVCCCAHIIJACCCCOCCCCSSCCCCCCCCCCCCCCABBBBKAAACCCCCCCCCCCCCCCCCCCCCCCCCCCCCABBBBBBA
CCCCCCCCCCCCCCCCCCCCCCCCCSCCCCCVCCCAHIIJACCCCOCCCCCSCCCCCCCCCCCCCCCABKKAIHHACCCCCCCCCCCCCCCCCCCCCCCCCCAAABBBBKAC
CCCCCCCCCCCCCCCCCCCCCCCCSSCCCCCVCCCAHIIJACCCCOOCCCCSSCCCCCCCCCCCCCCCAAAAHIIHACCCCCCCCCCCCCCCCCCCCCCCCAHHIABKKACC
CCCCCCCCCCCCCCCCCCCCCCCCSCCCCCVVCCCAHIIJACCCCCOCCCCCSSCCCCCCCCCCCCCCCCCCAHIIHACCCCCCCCCCCCCCCCCCCCCCAHIIJAAAACCC
CCCCCCCCCCCCCCCCCCCCCCCSSCCCCCVCCCCAHIIJACCCCCOCCCCCCSCCCCCCCCCCCCCCCCCCCAHJIHACCCCCCCCCCCCCCCCCCCAAHIJJACCCCCCC
CCCCCCCCCCCCCCCCCCCCCCSSCCCCCCVCCCCAHIIJACCCCCOOCCCCCSSCCCCCCCCCCCCCCCCCCCAAHIHAACCCCCCCCCCCCCCCCAHHIJAACCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCSCCCCCCVVCCCCAHIIJACCCCCCOCCCCCCSCCCCCCCCCCCCCCCCCCCCCAHIHHACCCCCCCCCCCCCCAHIIJACCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCSSCCCCCCVCCCCCAHIIJACCCCCCOCCCCCCSSCCCCCCCCCCCCCCCCCCCCCAHIIHACCCCCCCCCCCAAHIJJACCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCSCCCCCCCVCCCCCAHIIJACCCCCCOOCCCCCCSSCCCCCCCCCCCCCCCCCCCCCAHJIHACCCCCCCCCAHHIJAACCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCSSCCCCCCVVCCCCCAHIIJACCCCCCCOCCCCCCCSCCCCCCCCCCCCCCCCCCCCCCAAHIHAAAAAAAAAHIIJACCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCSSCCCCCCCVCCCCCCAHIIJACCCCCCCOCCCCCCCSSCCCCCCCCCCCCCCCCCAAAABBAHIHABBBBBAHIJJABAAAACCCCCCCCCC
CCCCCCCCCCCCCCCCCCCSCCCCCCCCVCCCCCCAHIIJACCCCCCCOCCCCCCCCSCCCCCCCCCCCCCCCAABBBBBBBAHIHABBBAHIJAABBBBBBAACCCCCCCC
CCCCCCCCCCCCCCCCCCSSCCCCCCCVVCCCCCCAHIIJACCCCCCCOOCCCCCCCSSCCCCCCCCCCCCCABBBBBBBBBBAHJABBBAHJABBBBBBBBBBACCCCCCC
CCCCCCCCCCCCCCCCCCSCCCCCCCCVCCCCCCCAHIIJACCCCCCCCOCCCCCCCCSSCCCCCCCCCCCABBBBBBBBBBBBAABBBBBAABBBBBBBBBBBBACCCCCC
CCCCCCCCCCCCCCCCCSSCCCCCCCCVCCCCCCCAHIIJACCCCCCCCOCCCCCCCCCSCCCCCCCCCCAABBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBKACCCCCC
CCCCCCCCCCCCCCCCCSCCCCCCCCVVCCCCCCCAHIIJACCCCCCCCOOCCCCCCCCSSCCCCCCCCCAABBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBKACCCCCC
CCCCCCCCCCCCCCCCSSCCCCCCCCVCCCCCCCCAHIIJACCCCCCCCCOCCCCCCCCCSCCCCCCCCCANABKBBBBBBBBBBBBBBBBBBBBBBBBBBBKKAACCCCCC
CCCCCCCCCCCCCCCSSCCCCCCCCCVCCCCCCCCAHIIJACCCCCCCCCOCCCCCCCCCSSCCCCCCCCAQSAABKKBBBBBBBBBBBBBBBBBBBBBKKKAATACCCCCC
CCCCCCCCCCCCCCCSCCCCCCCCCCVCCCCCCCCAHIIJACCCCCCCCCOOCCCCCCCCCSSCCCCCCCAQSNSAAABKKNKKBBBBNBBBBKKKNKKAAASSTACCCCCC
CCCCCCCCCCCCCCSSCCCCCCCCCVVCCCCCCCCAHIIJACCCCCCCCCCOCCCCCCCCCCSCCCCCCCAQSNSSSSAAANAABKKKKNKKKAAAANASSSSSTACCCCCC
CCCCCCCCCCCCCCSCCCCCCCCCCVCCCCCCCCCAHIIJACCCCCCCCCCOCCCCCCCCCCSSCCCCCCAQSNSSSSSSSNSSAAAAANAAASSSSNSSSSSSTACCCCCC
CCCCCCCCCCCCCSSCCCCCCCCCCVCCCCCCCCCAHIIJACCCCCCCCCCOOCCCCCCCCCCSCCCCCCAQSSNSSSSSSSNSSSSSSNSSSSSSSNSSSSSSTACCCCCC
DCDCDCDCDCDCDSDCDCDCDCDCVVDCDCDCDCDAHIIJACDCDCDCDCDCOCDCDCDCDCDSSCDCDCAQSSNSSSSSSSNSSSSSSSNSSSSSSSNSSSSSTADCDCDC
CCCCCCCCCCCCSSCCCCCCCCCCVCCCCCCCCCCAHIIJACCCCCCCCCCCOCCCCCCCCCCCSSCCCCAQSSNSSSSSSSNSSSSSSSNSSSSSSSNSSSSSTACCCCCC
CCCCCCCCCCCSSCCCCCCCCCCCVCCCCCCCCCCAHIIJACCCCCCCCCCCOOCCCCCCCCCCCSSCCCAQSSSNSSSSSSNNSSSSSSNNSSSSSSNSSSSSTACCCCCC
AAAAAAAAAAASAAAAAAAAAAAVVAAAAAAAAAAAHIIJAAAAAAAAAAAAAOAAAAAAAAAAASSAAAAQSSSNSSSSSSSNSSSSSSSNSSSSSSSNSSSSTAAAAAAA
EEEEEEEEEESSEEEEEEEEEEEVEEEEEEEEEEEAHIIJAEEEEEEEEEEEEOEEEEEEEEEEEESSEEAQSSSSNSSSSSSNSSSSSSSNSSSSSSSNSSSSTAEEEEEE
EFFFFFFFFFSFFFFFFFFFFFFVFFFFFFFFFFFAHIIJAFFFFFFFFFFFFOFFFFFFFFFFFFFSSFAQSSSSNSAAAAAANAAAAAANAAAAAAANSSSSTAFFFFFG
EFFFFFFFFSSFFFFFFFFFFFVVFFFFFFFFFFFAHIIJAFFFFFFFFFFFFOOFFFFFFFFFFFFFSFAQSSSANANNNNNNNNNNNNNNNNNNNNNANASSTAFFFFFG
EFFFFFFFSSFFFFFFFFFFFFVFFFFFFFFFFFFAHIIJAFFFFFFFFFFFFFOFFFFFFFFFFFFFSSAQSAANNNOOOOOONOOOOOOONOOOOOONNNAATAFFFFFG
EFFFFFFFSFFFFFFFFFFFFFVFFFFFFFFFFFFAHJJJAFFFFFFFFFFFFFOFFFFFFFFFFFFFFSAQANNOONOOOOOOONOOOOOONOOOOOOONONNAAFFFFFG
EFFFFFFSSFFFFFFFFFFFFVVFFFFFFFFFFFFFAAAAFFFFFFFFFFFFFFOOFFFFFFFFFFFFFSFANOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOONAFFFFFG
EFFFFFFSFFFFFFFFFFFFFVFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFOFFFFFFFFFFFFFFFANOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOPAFFFFFG
EFFFFFFSFFFFFFFFFFFFFVFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFOFFFFFFFFFFFFFFFFANPOOOOOOOOOOOOOOOOOOOOOOOOOOOPPAFFFFFFG
EFFFFFFFFFFFFFFFFFFFVVFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFOOFFFFFFFFFFFFFFFFAANPPPOOOOOOOOOOOOOOOOOOOPPPPAAFFFFFFFG
EFFFFFFFFFFFFFFFFFFFVFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFOFFFFFFFFFFFFFFFFFFAAAANPPPPPPPPPPPPPPPPPPAAAAFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFVFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFOFFFFFFFFFFFFFFFFFFFFFFAAAAAAAAAAAAAAAAAAAFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGG
```

#### pic_festival_table (48 x 28)

Legend: the picture palette (2.3).

```
CCCCCCCCCCCCCCCAAACCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
AAAAAAAACCCCCCANNNACCCCCCCCCCCCCCCCCCCCCCAAAAAAA
CQQQQQCAAAAAAAANOONACCCCCCCCCCCCCCAAAAAAAAQQQQQC
CCQSTCCCUUUUCCAAAAAAAAAAAAAAAAAAAAACNNNNCCCQSTCC
CCCQCCCCCUVWCCANNNNCCCQQQQCCCUUUUCCCNOPCCCCCQCCC
CCCCCCCCCCUCCCAHNPSCCCCQTCCCCCUWCCCCCNCCCCCCCCCC
CCCCCCCCCCCCCCAHJASCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCAHJAOSCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCSAHJAOCSCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCSCAHJAOCSCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCSCAHJACOCSCCCCCCCBBCCCCCCCCCCCCCCCCC
CCCCCCCCCCCSCCAHJACOCSCCCCCCCBKCCCCCCCCCCCCCCBBC
CCCCCCCCCCCSCVAHJACOCCSCCCCCCCHHCCCCCCCCCCCCHBKC
CCCCCCCCCCSCCVAHJACCOCCSCCCCCCCCHHCCCCCCCCHHJCCC
CCCCCCCCCSCCVCAHJACCOCCSCCCCCCCCCHHCAAAACHJCCCCC
CCCCCCCCCSCCVCAHJACCCOCCSCCCCCCAAAHHBBBHHJAACCCC
CCCCCCCCSCCCVCAHJACCCOCCCSCCCCABBBBBHBBHBBBBACCC
CCCCCCCSCCCVCCAHJACCCOCCCSCCCAABBBBBBBBBBBBBBACC
CCCCCCCSCCCVCCAHJACCCCOCCCSCCAQNBKKNKKNKKNKKAACC
DCDCDCSCDCDVDCAHJADCDCOCDCDSDAQNAAANAANAAANATADC
AAAAASAAAAVAAAAHJAAAAAOAAAASAAQSNSSNSSNSSSNSTAAA
EEEEESEEEEVEEEAHJAEEEEEOEEEESAQSNSSNAAANSSNSTAEE
EFFFSFFFFFVFFFAHJAFFFFFOFFFFSAQANAANNNNNAANAAAFG
EFFFSFFFFVFFFFAHJAFFFFFOFFFFFAANNNNONOONNNNNNAFG
EFFSFFFFFVFFFFFAAFFFFFFFOFFFFFANPNOONOOONOPNPAFG
EFFFFFFFFVFFFFFFFFFFFFFFOFFFFFFAAANPPPPPPPAAAFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFAAAAAAAAFFFFFG
EGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGG
```

#### pic_laboratory_zoom (112 x 72)

Legend: the picture palette (2.3).

```
XJXJXJXJXJXJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJXJXJXJXJXJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXEEEJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXEEFJXJXJXJXXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXXJX
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXEEFJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJEJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJXJXJXJAAAAAAAAAAEAAAAJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJXJXJXJXJXJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJAHHHHHHHHHEEEEHHAXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJAHIIIIIIIIEEEFIJAXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXXJXJXJXJXJXXJJJJJJAHJJJJJJJJJEFJJJAXJJJJJJJJJJJXJJJJJJJJJJJXXJXJXJXJXJXXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJAAAAAAAAAAAAAAAJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJABCCCCCCCCCDAJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJXJXJXJXJXJXJJJJJJJJJJJXJJJJJJJJABCEECCCCCCDAJJXJJJJJJJJJJJXJXJXJXJXJXJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJABCEEECCCCCDAJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJABCEEFCCCCCDAJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XXJXJXJXJXJXXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJABCEFCCCCCCDAJJXXJXJXJXJXJXXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJGABCCCCCCCCCDAGJGJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJGJGJABCCCCCCCCCDAJGXGJGJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJGJGJGJGABCCCCCCCCCDAGJGJGJGJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJXJ
XJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXGJGJGJGJABCCCCCCCCCDAJGXGJGJGJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJAAAAAAAAAAJJJXJJJJJJJJJJJGJGJGJGJGABCCCCCCCCCDAGJGJGJGJGJGJJJXJJJJJJAAAAAAAAJJJJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJAHHHHHHHHHHAJJXJJJJJJJJJJGXGJGJGJGJAAAAAAAAAAAAAJGXGJGJGJGJGJJXJJAAAABBBBBBBBAAAAJJJJJXXJXJXJXJXJXXJJJ
XJJJJJJJJJAHIIIIIIIIJAJJXJJJJJJJJJGJGJGJGJGJAABBBBBBBBBBBAAJGJGJGJGJGJGJXAABBBBCCCCCCCCBBBBAJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJAHJJJJJJJJJAJJXJJJJJJJJGJGXGJGJGAABBCCCCCCCCCCCBBAAGJGJGJGJCCCCCCCCCCCCCCCCCCCCCCBAJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJAAAAAAAAAAJJJXJXJXJXJGJGJGJGJGABBCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCJJJJJJJJJJJCCCCBAXJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJABCCCCCCDAJJJXJJJJJJGJGJGXGJAABCCCCCCCCCCCCCCCCCCCCCCCCCCCGJGABDCCCCCCCCCCCCCCCCDAJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJABCCCCCCDAJJJXJJJJJGJGJGJGJABBCCCCCCCCCCCCCCCCCCCCCBBAJGJGJGJGAABDDDCCCCCCCCDDDDAJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJABCCCCCCDAXJXXJJJJGJGJGJGXGABCCCCCCCCCCCCCCCCCCCCCCCCBAJGJGJGXGJAAAABDAAAADDAAAAJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJABCCCCCCDAJJJXJJJGJGJGJGJGABCCCCCCCCCCCCCCCCCCCCCCCCCDAGJGJGJGJGAAAAAABBBBAAAAAJJJJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJABCCCCCCDAJJJXJJJJGJGJGJGABCCCCCCCCCCCCCCCCCCCCCCCCCCCBAGJGJGXAABBBBBBCCCCBBBBBAAJJJJXJJJJJJJJJJJXJJJ
XJXJXJXJXJXABCCCCCCDAJJJXJJJGJGJGJGABCCCCCCCCCCCCCCCCCCCCCCCCCCCCCBAGJGJABBCCCCCCCCCCCCCCCBBAJJJXJJJJJJJJJJJXJJJ
XJJJJJJJJJJAAAAAAAAAAJJJXJJGJGJGJGJABCCCCCBCCCCCCCCCCCCCCCCCCCCCCCDAJGJGABCCCJJJJJJJJJJJCCCCBAJJXJJJJJJJJJJJXJJJ
XJJJJJJJJAABBBBBBBBBAAJJXJJJGJGJGJABCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCBAJGJABDCCCCCCJJJJCCCCCCDDAJJXJJJJJJJJJJJXJJJ
XJJJJJJJABBCCCCCCCCCBBAJXJJGJGJGJGABCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCDAGJGXAABDDCCCCCCCCCCDDDAAJJJXJJJJJJJJJJJXXJX
XJJJJJJABCCCCCCCCCCCCCBAAJGJGJGJGJABCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCDAJGJGJGAAABDDDDDDDDDAAAJJJJJXJJJAAAAAAJJXJJJ
XJJJJJABCCCCCCCCCCCCCCCBBAJGJGJGJGABCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCDAGJGXGJGAAAAAAAAAAAAAAJJJJJJXJJAHHHHHHAJXJJJ
XJJJJABCCCCCCCCCCCCCCCCCDAGJGJGJGABCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCBAGJGJAABBBBBBBBBBBBBBAAJJJJXJXAHIIIIJAJXJJJ
XJJJABCCCCCCCCCCCCCCCCCCCBAGJGJGJABCEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEECDAJGXABBCCCCCCCCCCCCCCBBAJJJXJJAHJJJJJAJXJJJ
XJJJABCCCCCCCCCCCCCCCCCCCCBAGJGJGABCEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEECDAGJABCCCCJJJJJJJJJJCCCCBAJJXJJJAAAAAAAJXJJJ
XJJABCCCCBCCCCCCCCCCCCCCCCDAJGJGJABCEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEECDAJGABCCCCCJJJJJJJJCCCCCDAJXXJJJABCCCDAJXJJJ
XJJABCCCCCCCCCCCCCCCCCCCCCDAGJGJGABCEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEECDAGJGABDDCCCCCCCCCCCCDDDAJJJXJJJABCCCDAJXJJJ
XJJABCCCCCCCCCCCCCCCCCCCCCCBAGJGJABCEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEECDAJGXGAAABDDDDDDDDDDDAAAJJJJXJJJAAAAAAAJXJJJ
XJJABCCCCCCCCCCCCCCCCCCCCCCDAJGJGJABCEEEEEEEEEEEEEEEEEEEEEEEEEEEEECDAJGJGJGJGAAAAAAAAAAAAJJJJJJJXJAABBBBBBAAXJJJ
XJABCSSSSSSSSSSSSSSSSSSSSSCDAGJGJGABCEEEEEEEEEEEEEEEEEEEEEEEEEEEEECDAGJGXGAAABBBBBBBBBBBBAAAJJJJXABBCCCCCCBBAJJJ
XJABCSSSSSSSSSSSSSSSSSSSSSCDAJGJGJABCEEEEEEEEEEEEEEEEEEEEEEEEEEEEECDAJGJGABBBCCCCCCCCCCCCBBBAJJJABCCCCCCCCCCBAJJ
XXJABCSSSSSSSSSSSSSSSSSSSSCDAGJGJGJABCEEEEEEEEEEEEEEEEEEEEEEEEEEECDAJGJGABCCCCCJJJJJJJJCCCCCBAJJABCCCCCCCCCCDAJJ
XJJABCSSSSSSSSSSSSSSSSSSSSCDAJGJGJGABCEEEEEEEEEEEEEEEEEEEEEEEEEEECDAGJGJABCCCCJJJJJJJJJJCCCCDACABCCBCCCCCCCCCBAJ
XJJABCSSSSSSSSSSSSSSSSSSSCDAJGJGJGJGABCEEEEEEEEEEEEEEEEEEEEEEEEECDAGJGJGXABDCCCCCCCCCCCCCCDCCCCABCCCCCCCCCCCCDAJ
XJJABCCSSSSSSSSSSSSSSSSSSCDAGJGJGJGJABCCEEEEEEEEEEEEEEEEEEEEEEECCDAJGJGJGJAABDDDDDDDDDDDDDCCCCJABCVVVVVVVVVVCDAJ
XJJJABCSSSSSSSSSSSSSSSSSCCDAJGJGJGJGXABCCEEEEEEEEEEEEEEEEEEEEEECDAJGJGJGXGJGAAAAAAAAAAAAAACJJJJABCVVVVVVVVVVCDAJ
XJJJABCCSSSSSSSSSSSSSSSSCDAJGJGJGJGJGJABCCEEEEEEEEEEEEEEEEEEECCDAJGJGJGJGJGJGJJJJJJJXJJJJJJJJJJABCVVVVVVVVVVCDAJ
XJJJJABCCSSSSSSSSSSSSSSCDAJJJGJGJGJGXGJABCCEEEEEEEEEEEEEEEEECCDAJGJGJGJGXGJGJJJJJJJJXJJJJJJJJJJABCCVVVVVVVVVCDAJ
XJJJJJABCCSSSSSSSSSSSCCDAJJJGJGJGJGJGJGJABCCCEEEEEEEEEEEEECCCDAJGJGJGJGJGJGJJJJJJJJJXJJJJJJJJJJJABCVVVVVVVVCDAJJ
XJJJJJJABDCCSSSSSSSCCCDAXJJJJGJGJGJGXGJGJABDCCCEEEEEEEEECCCDDAJGJGJGJGJGXGJJJJJJJJJJXJJJJJJJJJJJABCCCVVVVVCCDAJJ
XJJJJJJJAABDCCCCCCCCDDAJXJXJXJGJGJGJGJGJGJAABDDCCCCCCCCCDDDAAJGJGJGJGJGJGJGJJJJJJJJJXJXJXJXJXJXJXABDCCCCCCDDAJJJ
AAAAAAAAAAAABDDDDDDDAAAAAAAAAAAGAGAGAGAGAGAGAAABDDDDDDDDAAAGAGAGAGAGAGAGAGAAAAAAAAAAAAAAAAAAAAAAAAAABDDDDDAAAAAA
HHHHHHHHHHHHAAAAAAAAHHHHHHHHHHHHGHGHGHGHGHGHGHGAAAAAAAAAGHGHGHGHGHGHGHGHGHHHHHHHHHHHHHHHHHHHHHHHHHHHAAAAAAHHHHHH
HIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIGIGIGIGIGIGIGIGIGIGIGIGIGIGIGIGIGIGIGIGIGIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIJ
HIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIGIGIGIGIGIGIGIGIGIGIGIGIGIGIGIGIGIGIGIGIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIJ
HIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIGIGIGIGIGIGIGIGIGIGIGIGIGIGIGIGIGIGIGIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIJ
HIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIGIGIGIGIGIGIGIGIGIGIGIGIGIGIGIGIGIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIJ
HIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIGIGIGIGIGIGIGIGIGIGIGIGIGIGIGIGIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIJ
HIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIGIGIGIGIGIGIGIGIGIGIGIGIGIGIGIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIJ
HIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIGIGIGIGIGIGIGIGIGIGIGIGIGIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIJ
HIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIGIGIGIGIGIGIGIGIGIGIGIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIJ
HIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIGIGIGIGIGIGIGIGIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIJ
HIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIGIGIGIGIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIJ
HIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIJ
HIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIJ
HIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIJ
HIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIJ
HJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJ
```

#### pic_laboratory_table (48 x 28)

Legend: the picture palette (2.3).

```
XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
XXXXXXXXXXXXXXXXXXXXXEXXXXXXXXXXXXXXXXXXXXXXXXXX
JJJJJJJJJJJJJJJJJJJHHHHEHJJJJJJJJJJJJJJJJJJJJJJJ
JJJJJJJJJJJJJJJJJJJABBBBAJJJJJJJJJJJJJJJJJJJJJJJ
JJJJJJJJJJJJJJJJJJJABCCDAJJJJJJJJJJJJJJJJJJJJJJJ
JJJJJJJJJJJJJJJJJJJABECDAJJJJJJJJJJJJJJJJJJJJJJJ
JJJJJJJJJJJJJJJJJJJABCCDAJJJJJJJJJJJJJJJJJJJJJJJ
JJJJJAAAAJJJJJJJJGJABAADAGJGJJJJJJJJJJJJJJJJJJJJ
JJJJHHHHHAJJJJJJGJAAABBAAAGJGJJJJBBBBBJJJJJJJJJJ
JJJJABCCDAJJJJJGJABBBCCBBBCCCCCCCJJJJJBBJJJJJJJJ
JJJJABCCDAJJJJGJABCCCCCCCCBAGJGJJBDDDDJJJJJJJJJJ
JJJJAAAADAJJJGJABCCCCCCCCCCBAGJGBBBBBBBJJJJJJJJJ
JJJJABBBAAJJGJGABCBCCCCCCCCDAJGBDJJJJJDBJJJJJJJJ
JJJABCCCBBAGJGJABCCCCCCCCCCCBAJGJGBDDJJJJJJHHHJJ
JJABCCCCCCBAGJABCCCCCCCCCCCCDAGJBBBBBBBJJJABBAJJ
JABCBCCCCCDAJGABEEEEEEEEEEEEDAJBDDDDDDDBJJAAAAJJ
JABCCCCCCCDAGJGABEEEEEEEEEEEDAGJGJJJJJJJJJABBAJJ
JABSSSSSSSDAJGJABEEEEEEEEEEDAGJBBBBBBBBBJABCCBAJ
JABSSSSSSSDAGJGABEEEEEEEEEEDAJGJBDDDDDCCABCCCCBA
JJABSSSSSSDAJGJGABEEEEEEEEDAJGJGJJJJJJJJABVVVVDA
AAABDSSSDDAAGAGAGABDEEEEDDAAGAGAGAAAAAAAAABVVDDA
HHHAABDDAAHHHGHGHGAABDDDAAHGHGHGHHHHHHHHHHABDAAH
HIIIIAAAIIIIIIGIGIGIAAAAGIGIGIGIIIIIIIIIIIIAAIIJ
HIIIIIIIIIIIIIIGIGIGIGIGIGIGIGIIIIIIIIIIIIIIIIIJ
HIIIIIIIIIIIIIIIGIGIGIGIGIGIGIIIIIIIIIIIIIIIIIIJ
HIIIIIIIIIIIIIIIIIIGIGIGIGIIIIIIIIIIIIIIIIIIIIIJ
HIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIJ
HJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJ
```

#### pic_chapel_zoom (112 x 72)

Legend: the picture palette (2.3).

```
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAQQACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAQSSQACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAQSSSSQACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAAQSSSSSSQAACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAQQSSSSSSSSQQACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAQSSSSSSSSSSSSQACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAAQSSSSSSSSSSSSSSQAACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAQQTTTTTTTTTTTTTTTTQQACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAAAAAAAAAAAAAAAAAAAACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAKLLLLLLXXLLLLLMACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAKLLLXXXXXXXXLLMACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAKLLLXXXXXXXXLLMACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAKLLXXXXXXXXXLLMACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAKLLXXXXNNXXXLLMACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAKLLXXXNOONXXLLMACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAKLLXXXNOOPXXLLMACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAKLLXXXNPPPXXLLMACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAKLLXXXXXXXXXLLMACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAKLLXXXXXXXXXLLMACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAKLLXXXXXXXXXLLMACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAKMMMMMMMMMMMMMMACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAAAAAAAAAAAAAAAACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAAQSSSSSSSSSSSSSSQAACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAAQQSSSSSSSSSSSSSSSSQQAACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAQQSSSSSSSSSSSSSSSSSSSSQQACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAAQSSSSSSSSSSSSSSSSSSSSSSSSQAACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAAQQSSSSSSSSSSSSSSSSSSSSSSSSSSQQAACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAQQSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSQQACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAAQSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSQAACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAQQSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSQQACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCAAQSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSQAACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCAAAAAAACCCCCCCCCCCCCCAAQQSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSQQAACCCCCCCCCCCAAAAAAAAACCCCCCCCCCC
CCCCCCCCAAEEEEEEEAACCCCCCCCCCCAQQSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSQQACCCCCCCCAAEEEEEEEEEAACCCCCCCCC
CCCCCCCAEEFFFFFFFEEACCCCCCCCCAQTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTTQACCCCCCAEEFFFFFFFFFEEACCCCCCCC
CCCCCCAEFFFFFFFFFFFEACCCCCCCCCAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACCCCCCAEFFFFFFFFFFFFFEACCCCCCC
CCCCCAEFFFFFFFFFFFFFEADDDDDDDDCCAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMADDDDDDDDAEFFFFFFFFFFFFFFFEACCCCCC
CCCCCAEFFFFFFFFFFFFFGAFFFFFFFFDDAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMAFFFFFFFAEFFFFFFFFFFFFFFFFFEACCCCC
CCCCAEFFFFFFFFFFFFFFFEAFFFFFFFFFAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMAFFFFFFAEFFFFFFFFFFFFFFFFFFFEACCCC
CCCDAEFFFFFFFFFFFFFFFGAFFFFFFFFFAKLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLMAFFFFFAEFFFFFFFFFFFFFFFFFFFFGACCCC
CDDAEFFFFFFFFFFFFFFFFFEAFFFFFFFFAKLLLAAAAALLLLLLLLLLLLLLLLLLLLLLLLLLLLAAAAALLMAFFFFFAEFFFFFFFFFFFFFFFFFFFFFEACCC
DFFAEFFFFFFFFFFFFFFFFFGAFFFFFFFFAKLLANNNNNALLLLLLLLLLLLLLLLLLLLLLLLLLANNNNNALMAFFFFFAEFFFFFFFFFFFFFFFFFFFFFGACCC
DFFAEFFFFFFFFFFFFFFFFFGAFFFFFFFFAKLANOOOOPALLLLLLLLLLAAAAAALLLLLLLLLLANOOOONAMAFFFFAEFFFFFFFFFFFFFFFFFFFFFFGACCC
DFAEFFFFFFFFFFFFFFFFFFGAFFFFFFFFAKLANOOOOONALLLLLLLAAXXXXXAAALLLLLLLANOOOOOPAMAFFFFAEFFFFFFFFFFFFFFFFFFFFFFGACCC
DFAEFFFFFFFFFFFFFFFFFFGAFFFFFFFFAKLANOOOOOPALLLLLLAXXXXXXXXXAALLLLLLANOOOOOPAMAFFFFAEFFFFFFFFFFFFFFFFFFFFFFFEACC
DFAEFFFFFFFFFFFFFFFFFFFEAFFFFFFFAKLANOOOOOPALLLLLAXXXXXXXXXXXAALLLLLANOOOOOPAMAFFFFAEFFFFFFFFFFFFFFFFFFFFFFFGADC
DFAEFFFFFFFFFFFFFFFFFFGAFFFFFFFFAKLANOOOOOPALLLLLAXXXXXXXXXXXAALLLLLANOOOOOPAMAFFFFAEFFFFFFFFFFFFFFFFFFFFFFFGAGC
DFAEFFFFFFFFFFFFFFFFFFGAFFFFFFFFAKLANOOOOOPALLLLAXXXXXXXXXXXXXAALLLLANOOOOOPAMAFFFFAEFFFFFFFFFFFFFFFFFFFFFFFGAFD
DFFAEFFFFFFFFFFFFFFFFFGAFFFFFFFFAKLANOOOOOPALLLLAXXXXXXXXXXXXXAALLLLANOOOOOPAMAFFFFAEFFFFFFFFFFFFFFFFFFFFFFGAFFG
DFFAEFFFFFFFFFFFFFFFFFGAFFFFFFFFAKLANOOOOOPALLLLAXXXXXXNNNXXXXAALLLLANOOOOOPAMAFFFFFAEFFFFFFFFFFFFFFFFFFFFFGAFFG
DFFAEFFFFFFFFFFFFFFFFFGAFFFFFFFFAKLANOOOOOPALLLLAXXXXXXNNOXXXAALLLLLANOOOOOPAMAFFFFFAEFFFFFFFFFFFFFFFFFFFFFGAFFG
DFFAEFFFFFFFFFFFFFFFFGAFFFFFFFFFAKLANOOOOOPALLLLAXXXXXNNNOXXXAALLLLLANOOOOOPAMAFFFFFAEFFFFFFFFFFFFFFFFFFFFGAFFFG
DFFFAEFFFFFFFFFFFFFFFGAFFFFFFFFFAKLANOOOOOPALLLLAXXXXXNNNOXXXAALLLLLANOOOOOPAMAFFFFFFAEFFFFFFFFFFFFFFFFFFFGAFFFG
DFFFAEFFFFFFFFFFFFFFGAFFFFFFFFFFAKLANOOOOOPALLLLAXXXXXXNNOXXXAALLLLLANOOOOOPAMAFFFFFFFAEFFFFFFFFFFFFFFFFFGAFFFFG
DFFFFAEFFFFFFFFFFFFFGAFFFFFFFFFFAKLANPPPPPPALLLLAXXXXXXNOXXXXAALLLLLANPPPPPPAMAFFFFFFFAEFFFFFFFFFFFFFFFFGAFFFFFG
DFFFFFAEFFFFFFFFFFFGAFFFFFFFFFFFAKLLAAAAAAALLLLLAXXXXXBBBXXXXAALLLLLLAAAAAAALMAFFFFFFFFAEGFFFFFFFFFFFFFGAFFFFFFG
DFFFFFFAEFFFFFFFFFGAFFFFFFFFFFFFAKLLLLLLLLLLLLLLAXXXXXBBBXXXXAALLLLLLLLLLLLLLMAFFFFFFFFFAAEFFFFFFFFFFGGAFFFFFFFG
DFFFFFFFAEGGFFFGGGAFFFFFFFFFFFFFAKLLLLLLLLLLLLLLAXXXXXBBBXXXXAALLLLLLLLLLLLLLMAFFFFFFFFFFFAEGGGFFFGGGAAFFFFFFFFG
DFFFFFFFFAAAEGGAAAFFFFFFFFFFFFFFAKLLLLLLLLLLLLLLAXXXXXBBBXXXXAALLLLLLLLLLLLLLMAFFFFFFFFFFFFAAAAEGGAAAFFFFFFFFFFG
DFFFFFFFFFFAAAAAFFFFFFFFFFFFFFFFAKLLLLLLLLLLLLLLAXXXXXBBBXXXXAALLLLLLLLLLLLLLMAFFFFFFFFFFFFFFFAAAAAFFFFFFFFFFFFG
DFFFFFFFFFFAHIJAFFFFFFFFFFFFFFFFAKLLLLLLLLLLLLLLAXXXXXBBBXXXXAALLLLLLLLLLLLLLMAFFFFFFFFFFFFFFFAHIJAFFFFFFFFFFFFG
AAAAAAAAAAAAHIJAAAAAAAAAAAAAAAAAAKLLLLLLLLLLLLLLAXXXXXBBBXXXXAALLLLLLLLLLLLLLMAAAAAAAAAAAAAAAAAHIJAAAAAAAAAAAAAA
EEEEEEEEEEEAHIJAEEEEEEEEEEEEEEEEAKLLLLLLLLLLLLLLAXXXXXBBBXXXXAALLLLLLLLLLLLLLMAEEEEEEEEEEEEEEEAHIJAEEEEEEEEEEEEE
EFFFFFFFFFFAHJJAFFFFFFFFFFFFFFFFAKMMMMMMMMMMMMMMAAAAAABBBAAAAAAMMMMMMMMMMMMMMMAFFFFFFFFFFFFFFFAHJJAFFFFFFFFFFFFG
EFFFFFFFFFFFAAAFFFFFFFFFFFFFFFFFFAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFFFFFFFFFFFFFFFFFAAAFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGG
```

#### pic_chapel_table (48 x 28)

Legend: the picture palette (2.3).

```
CCCCCCCCCCCCCCCCCCCCCCAQQACCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCAAQSSQAACCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCAQQTTTTQQACCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCAAAAAAAAACCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCAKLXXXXMACCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCAKLXNNLMACCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCAKLXNPLMACCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCAKMXXXMMACCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCAAAAAAAAAACCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCAAQQSSSSSSQQAACCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCAAQQSSSSSSSSSSQQAACCCCCCCCCCCCCCC
CCCCCAACCCCCCCAQQSSSSSSSSSSSSSSQQACCCCCCAAACCCCC
CCCAAEEAACCCCAQTTTTTTTTTTTTTTTTTTQACCCAAEEEAACCC
CCAEEFFEEACCCAAAAAAAAAAAAAAAAAAAAACCCAEEFFFEEACC
CAEFFFFFGACCCAKLLLLLLLLLLLLLLLLLMACCAEFFFFFFFEAC
CAEFFFFFFEADDAKLNLLLLLLAALLLLLLNMADAEFFFFFFFFGAC
DAEFFFFFFGAFFAKNONLLLAAXAAALLLNONAFAEFFFFFFFFGAC
AEFFFFFFFGAFFAKNOPLLAXXXXXAALLNOPAFAEFFFFFFFFFEA
DAEFFFFFFGAFFAKNOPLLAXXXXXAALLNOPAFAEFFFFFFFFGAD
DAEFFFFFFGAFFAKNOPLLAXXNXXAALLNOPAFAEFFFFFFFFGAG
DAEFFFFFGAFFFAKNPPLLAXXOXAALLLNPPAFFAEFFFFFFGAFG
DFAEGGGGAFFFFAKLLLLLAXXBXAALLLLLMAFFFAEGGGGGAFFG
DFFAAAAAFFFFFAKLLLLLAXXBXAALLLLLMAFFFFAAAAAAFFFG
AAAAHJAAAAAAAAKMMMMMAAABAAAMMMMMMAAAAAAAHJAAAAAA
EEEEAAEEEEEEEEAAAAAAAAAAAAAAAAAAAEEEEEEEAAEEEEEE
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFG
EGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGG
```

#### pic_adventurer_zoom (112 x 72)

Legend: the picture palette (2.3).

```
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCAQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQQACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCAQSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSQACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCAQSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSQACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCAQSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSTACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCAQSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSQACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCAQSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSTACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCAQSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSTACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCAQSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSTACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCAQSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSSTACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCAQTSSSSSSSSSSSSSSSSSSSSSSSSSSSSSTTACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCAAQTTTTTTTTTTTTTTTTTTTTTTTTTTTTAACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCAAAAAAAAAAAAAAAAAAAAAAAAAAAAACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCAHIIIIJJJIIIIIIIIIIIIIJJJIIHACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCAHIIIIIJJJIIIIIIIIIIIIIJJJIIIHACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCAHIIIIIIJJJIIIIIIIIIIIIIJJJIIIIHACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCACCCCCCC
CCCCCCAHIIIIIIIJJJIIIIIIIIIIIIIJJJIIIIJACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCDDDDDDDDDDDDDDDDDCCCCCCAAAAAAAAAAABACCCCCC
CCCCCCAHIIIIIIIJJJIIIIIIIIIIIIIJJJIIIIJACCCCCCCCCCCCCCCCCCCCCCCDDDDDDDFFFFFFFFFFFFAAAAAAAAAAABBBBBBBBBBBKACCCCCC
CCCCCCAHIIIIIIIJJJIIIIIIIIIIIIIJJJIIIIJACCCCCCCCCCCCCCCCCCCDDDDFFFFFFFFAAAAAAAAAAABBBBBBBBBBBBBBBBBBBBBBBBACCCCC
CCCDDDAHIIIIIIIJJJIIIIIIIIIIIIIJJJIIIIJADCCCCCCCCCCCCCCCDDDFAAAAAAAAAAABBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBKACCCCC
CDDFFFAHIIIIIIIJJJIIIIIIIIIIIIIJJJIIIIJAFDDDCCCCCCCCCDDDFFAABBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBKACCCCC
DFFFFFAHIIIIIIIJJJIIIIIIIIIIIIIJJJIIIIJAFFFFDCCCCCCDDFFFFABBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBSBBBBBBBBBSBBBBKACCCCC
DFFFFFAHIIIIIIIJJJIIIIIIIIIIIIIJJJIIIIJAFFFFFDDCCDDFFFFFFABBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBSSBBBBBBBSSBBBBKACCCCC
DFFFFFAHIIIIIIIJJJIIIIIIIIIIIIIJJJIIIIJAFFFFFFFDDFFFFFFFFFABBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBSSBBBBBSSBBBBBKADDCCC
DFFFFFAHIIIIIIIJJJIIIIIIIIIIIIIJJJIIIIJAFFFFFFFFFFFFFFFFFFABBBBBBBBBBBBKBBBBBBBBBBBBBBBBBBBBSSBBBSSBBBBBBKAFFDCC
DFFFFFAHIIIIIIIJJJIIIIIIIIIIIIIJJJIIIIJAFFFFFFFFFFFFFFFFFFABBBBBBBBBBBKLKBBBBBBBBBBBBBBBBBBBBSSBBSBBBBBBBBBAFFDC
DFFFFFAHIIIIIIIJJJIIIIIIIIIIIIIJJJIIIIJAFFFFFFFFFFFFFFFFFFABBBBBBBBBBKLLLKBBBBBBBBBBBBBBBBBBBBSSSSBBBBBBBBKAFFGC
DFFFFFAHIIIIIIIJJJIIIIIIIIIIIIIJJJIIIIJAFFFFFFFFFFFFFFFFFFABBBBBBBBBBKLLLLKBBBBBBBBBBBBBBBBBBBBSSBBBBBBBBBKAFFFD
DFFFFFAHIIIIIIIJJJIIIIIIIIIIIIIJJJIIIIJAFFFFFFFFFFFFFFFFFFABBBBBBBBBKMMMMMMKBBBBBBBBBBBBBBBBBBSSSSBBBBBBBBKAFFFG
DFFFFFAHIIIIAAAJJJAAAAAAAAAAAAAJJJIIIIJAFFFFFFFFFFFFFFFFFFABBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBSSBBSBBBBBBBBKAFFFG
DFFFFFAHIIIAHHHJJJHHHHHHHHHHHHHJJJAIIIJAFFFFFFFFFFFFFFFFFFFABBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBSSBBBSSBBBBBBBKAFFFG
DFFFFFAHIIIAHIIJJJIIIIIIIIIIIIIJJJAIIIJAFFFFFFFFFFFFFFFFFFFABBBBBBBBBBBBBBBBBBBBBBBBBBBBBBSSSBBBBBSSSBBBBBKAFFFG
DFFFFFAHIIIAHIIJOJIIIIIIIIIIIIIJOJAIIIJAFFFFFFFFFFFFFFFFFFFABBBBBBBBBBBBBBBBBBBBBBBBBBBJBBSSBBBBBBBSSBBBBBKAFFFG
DFFFFFAHIIIAHIIIIIIIIIIIIIIIIIIIIJAIIIJAFFFFFFFFFFFFFFFFFFFABBBBBBBBBBBBBBBBBBBBBBBBBBBJBBBBBBBBBBBBBBBBBBBBAFFG
DFFFFFAHIIIAHIIIIIIIIIIIIIIIIIIIIJAIIIJAFFFFFFFFFFFFFFFFFFFABBBBBBBBBBBBBBBBBBBBBBBBBJJBBBBBBBBBBBBBBBBBBBBKAFFG
DFFFFFAHIIIAHIIIIIIIIIIIIIIIIIIIIJAIIIJAFFFFFFFFFFFFFFFFFFFABBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBKAFFG
DFFFFFAHIIIAHIIIIIIIIIIIIIIIIIIIIJAIIIJAFFFFFFFFFFFFFFFFFFFABBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBKAFFG
DFFFFFAHIIIAHIIIIIIIIIIIIIIIIIIIIJAIIIJAFFFFFFFFFFFFFFFFFFFFABBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBKAFFG
AAAAAAAHIIIAHIIIIIIIIIIIIIIIIIIIIJAIIIJAAAAAAAAAAAAAAAAAAAAAABBBBBBBBBBBBBBBBBBBBBJJBBBBBBBBBBBBBBBBBBBBBBBKAAAA
NNNNNNAHIIIAHIIIIIIIIIIIIIIIIIIIIJAIIIJANNNNNNNNNNNNNNNNNNNNABBBBBBBBBBBBJBBBBBBBBJBBBBBBBBBBBBBVVVVVVVVVBBKANNN
NOOOOOAHIIIAHIIIIIIIIIIIIIIIIIIIIJAIIIJAOOOOAAAAAAAAOOOOOOOOABBBBBBBBBBBBBJJJJBBBJBBBBBBBBBBBBBBBBBBBBBBBBBBBAOP
NOOOOOAHIIIAHIIIIIIIIIIIIIIIIIIIIJAIIIJAOOAANNNNNNNNAAAOOOOOABBBBBBBBBBBBBBBBBBBBJBBBBBBBBBBBBBBBBBBBBBBBBBBKAOP
NOOOOOAHIIIAHJJJJJJJJJJJJJJJJJJJJJAIIIJAAANNOOPPPPOONNNAOOOOABBBBBBBBBJBBBBBBBBBBBBBBBBBBBBBBBBBBVVVVVVVVVBBKAOP
NOOOOOAHIIIIAAAAAAAAAAAAAAAAAAAAAAIIIIJANNOPPPAAAAAPPOONAOOOABBBBBBBBJBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBKAOP
NOOOOOAHIIIIIIIIIIIIIIIIIIIIIIIIIIIIIIANOOPAAANNNNNAANOONAOOABBBBBBBJBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBKAOP
NOOOOOAHIIIIIIIIIIIIIIIIIIIIIIIIIIIIIANOOPAANNOOOOONNANOONAOOABBBBBJBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBKAOP
NOOOOOAHIIIIIIIIIIIIIIIIIIIIIIIIIIIIIANOPANNOPPPPPPOONANOONAOABBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBKAOP
NOOOOOAHIIIIIIIIIIIIIIIIIIIIIIIIIIIIANOPAANOPAAAAAANOONANOPAOABBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBKAOP
NOOOOOAHJJJJJJJJJJJJJJJJJJJJJJJJJJJJANOPANOPAOOOOOOANOPANOPAOABBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBAP
NOOOOOOAAAAAAAAAAAAAAAAAAAAAAAAAAAAAANOPANOPAOOOOOOANOPANOPAOABBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBKKKKKKKKKKKAP
NOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOANOPANOPAOOOOOOANOPANOPAOABBBBBBBBBBBBBBBBBBBBBBBBBBKKKKKKKKKKKAAAAAAAAAAAOP
NOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOANOPAANONAAAAAANOOPANOPAOABBBBBBBBBBBBBBBKKKKKKKKKKKAAAAAAAAAAAOOOOOOOOOOOOP
NOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOANONANPONNNNNNOOPANOOPAOOABBBKKKKKKKKKKKAAAAAAAAAAAOOOOOOOOOOOOOOOOOOOOOOOP
NOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOANOONAANPOOOOOPPANOOPAOOOABKKAAAAAAAAAAAOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOP
NOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOANOONAAANPPPPAANOOPAOOOOOAAAOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOP
NOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOANPONNNAAAAANNOOPAOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOP
NOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOAANPOOONNNOOPPPAOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOP
NOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOAANPPPPPPPAAAOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOP
NOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOAAAAAAAAOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOP
NOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOP
NPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPPP
```

#### pic_adventurer_table (48 x 28)

Legend: the picture palette (2.3).

```
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCCCAAAAAAAAAAACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCAAQQQQQQQQQQQACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCAQQSSSSSSSSSSSQACCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCAQSSSSSSSSSSSSSQACCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCAQSSSSSSSSSSSSTACCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCAQTTTTTTTTTTTTTACCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCCAAAJAAAAAAJAAACCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
CCAHIIJIIIIIIJIIHACCCCCCCCCCCCCCCCCAAAAAAAAAACCC
CCAHIIJIIIIIIJIIJACCCCCCCAAAAAAAAAABBBBBBBBBBACC
CCAHIIJIIIIIIJIJACCCCCCCABBBBBBBBBBBBBBSBBBSKACC
DDAHIIJIIIIIIJIJADDDCCDDABBBBBBBBBBBBBBSBBSBBBAC
DFAHIIJIIIIIIJIJAFFFDDFFABBBBBBBBBBBBBBBSSBBBKAC
DFAHIAJAAAAAAJIJAFFFFFFFABBBBBBBBBBBBBBBSSBBBKAD
DFAHAHOHHHHHHOAJAFFFFFFFFABBBBBBBBBBBBBSBBSBBKAG
DFAHAHIIIIIIIJAJAFFFFFFFFABBBBBBBBBBBJBSBBBSBKAG
AAAHAHIIIIIIIJAJAAAAAAAAAABBBBBBBBBBJBBBBBBBBKAA
NNAHAHIIIIIIIJAJANNAAAANNABBBBBBBBBBJBBBBBBBBKAN
NOAHAHJJJJJJJJAJAAANANNAOABBBBBJJJBJBBBBBBBBBBBA
NOAHIAAAAAAAAAIJANAANAANAABBBJJBBBBBBBBBBBBBBBKA
NOAHJJJJJJJJJJJANANNANNANABBBJBBBBBBBBBBBBBBBBKA
NOOAAAAAAAAAAAAANANAOANNAAABBBBBBBBKKKKKKKKKKKKA
NOOOOOOOOOOOOOOANANNANPANAABKKKKKKKAAAAAAAAAAAAP
NOOOOOOOOOOOOOOOANAANPANPAOAAAAAAAAOOOOOOOOOOOOP
NOOOOOOOOOOOOOOOOANNAAPAAOOOOOOOOOOOOOOOOOOOOOOP
NPPPPPPPPPPPPPPPPPAAAAAPPPPPPPPPPPPPPPPPPPPPPPPP
```

## 6. Sprites

### 6.1 Type icons (7 x 7)

Paper on Ink, so they read on every band, in the log and on the details screen. On a table card: at the band's row 64; on a zoom card: row 161.

#### icon_coin (7 x 7, origin (0, 0))

Type icon: Treasure.

Legend: `A` Ink `2A1A1C`; `B` Paper `F4E8CB`; `C` Paper Shade `D9C9A3`.

```
..AAA..
.ABBBA.
ABBCBBA
ABCACBA
ABBCBCA
.ABCCA.
..AAA..
```

#### icon_banner (7 x 7, origin (0, 0))

Type icon: Victory.

Legend: `A` Ink `2A1A1C`; `B` Paper `F4E8CB`; `C` Paper Shade `D9C9A3`.

```
AAAAAAA
ABBBBBA
ABBABCA
ABAAACA
ABBCBCA
ABCACCA
AA.A.AA
```

#### icon_scroll (7 x 7, origin (0, 0))

Type icon: Action.

Legend: `A` Ink `2A1A1C`; `B` Paper `F4E8CB`; `C` Paper Shade `D9C9A3`.

```
.AAAAAA
ABABBBA
AABBBBA
.ABAABA
.ABBBBA
.ABAACA
AAAAAA.
```

#### icon_sword (7 x 7, origin (0, 0))

Type icon: Attack.

Legend: `A` Ink `2A1A1C`; `B` Paper `F4E8CB`; `C` Paper Shade `D9C9A3`.

```
.....AA
....ABA
...ABA.
A.ABA..
.ACA...
.AAA...
A..A...
```

#### icon_shield (7 x 7, origin (0, 0))

Type icon: Reaction.

Legend: `A` Ink `2A1A1C`; `B` Paper `F4E8CB`; `C` Paper Shade `D9C9A3`.

```
AAAAAAA
ABBABBA
ABBABCA
AAAAAAA
.ABACA.
..ACA..
...A...
```

#### icon_skull (7 x 7, origin (0, 0))

Type icon: Curse.

Legend: `A` Ink `2A1A1C`; `B` Paper `F4E8CB`; `C` Paper Shade `D9C9A3`.

```
.AAAAA.
ABBBBBA
AAABAAA
AAABAAA
.ABABA.
.ABBCA.
.AAAAA.
```

### 6.2 Glance tokens (5 x 5)

Drawn 1 px after a 3 x 5 number on the price strip.

#### tok_card (5 x 5, origin (0, 0))

Glance token: a card (+1 CARD): two cards, one behind the other.

Legend: `A` Ink `2A1A1C`; `B` Paper `F4E8CB`.

```
AAA..
ABAAA
ABABA
AAABA
..AAA
```

#### tok_action (5 x 5, origin (0, 0))

Glance token: an action (+1 ACTION): a play arrow.

Legend: `A` Ink `2A1A1C`; `B` Paper `F4E8CB`.

```
A....
AA...
ABA..
AA...
A....
```

#### tok_buy (5 x 5, origin (0, 0))

Glance token: a buy (+1 BUY): a purse.

Legend: `A` Ink `2A1A1C`; `B` Paper `F4E8CB`.

```
.A.A.
..A..
.ABA.
ABBBA
.AAA.
```

#### tok_coin (5 x 5, origin (0, 0))

Glance token: a coin (+1 COIN).

Legend: `A` Ink `2A1A1C`; `E` Treasure 5 `5E3A16`; `F` Treasure 3 `DDA43A`.

```
.EEE.
EFFFE
EFAFE
EFFFE
.EEE.
```

#### tok_vp (5 x 5, origin (0, 0))

Glance token: a victory point.

Legend: `G` Victory 5 `4A1A22`; `H` Victory 3 `BF4A4E`.

```
GGGGG
GHHHG
GHHHG
.GHG.
..G..
```

### 6.3 Coins

#### coin_1 (8 x 8, origin (0, 0))

The coin: the coin counter and in text ("COSTS (coin) 4"). Frame 1.

Legend: `1235` tones 1, 2, 3, 5 of the Treasure row (`FFF0B8`, `F5CD6A`, `DDA43A`, `5E3A16`).

```
..5555..
.522335.
52133335
52333335
53333335
53333335
.533335.
..5555..
```

#### coin_2 (8 x 8, origin (0, 0))

The coin, frame 2: the glint. Shown for 120 ms every 2.4 s on the coin counter only.

Legend: `1235` tones 1, 2, 3, 5 of the Treasure row (`FFF0B8`, `F5CD6A`, `DDA43A`, `5E3A16`).

```
..5555..
.512335.
51113335
52133335
53333335
53333335
.533335.
..5555..
```

#### cost_13 (13 x 13, origin (0, 0))

The cost badge of a table card, at (5, 47) on the card. The digit is 3 x 5 in Ink, centred: x + 5, y + 4.

Legend: `12345` tones 1, 2, 3, 4, 5 of the Treasure row (`FFF0B8`, `F5CD6A`, `DDA43A`, `A26C24`, `5E3A16`).

```
....55555....
..552222255..
.55222333255.
.52133333345.
5223333333345
5223333333345
5233333333345
5233333333345
5233333333345
.52333333345.
.55433333455.
..554444455..
....55555....
```

#### cost_16 (16 x 16, origin (0, 0))

The cost badge of a zoom card, at (7, 6) on the card. The digit is 5 x 7 in Ink at x + 5, y + 5 (a 2 digit cost is not in this game).

Legend: `12345` tones 1, 2, 3, 4, 5 of the Treasure row (`FFF0B8`, `F5CD6A`, `DDA43A`, `A26C24`, `5E3A16`).

```
.....555555.....
...5522222255...
..552222332255..
.55223333333255.
.52213333333345.
5223333333333445
5223333333333345
5223333333333345
5233333333333345
5233333333333345
5223333333333445
.52333333333345.
.55233333333455.
..554433334455..
...5544444455...
.....555555.....
```

### 6.4 Counters (12 x 12)

On the status bar. The "just changed" frame shows for 400 ms when the number changes, with the coin roll (section 10).

#### cnt_action_1 (12 x 12, origin (0, 0))

Actions counter: a woad play tab.

Legend: `A` Ink `2A1A1C`; `B` Paper `F4E8CB`; `D` Action 3 `7392B4`.

```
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
............
```

#### cnt_buy_1 (12 x 12, origin (0, 0))

Buys counter: a purse with a red seal.

Legend: `A` Ink `2A1A1C`; `B` Paper `F4E8CB`; `C` Paper Shade `D9C9A3`; `K` Victory 3 `BF4A4E`.

```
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
............
```

#### cnt_coin_1 (12 x 12, origin (0, 0))

Coins counter: a struck coin.

Legend: `F` Treasure 3 `DDA43A`; `G` Treasure 5 `5E3A16`; `H` Treasure 2 `F5CD6A`.

```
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
............
```

#### cnt_action_2 (12 x 12, origin (0, 0))

The action counter, "just changed": shown for 400 ms after the number changes.

Legend: `B` Paper `F4E8CB`; `D` Action 3 `7392B4`; `I` Lit 1 `FFFBE0`; `J` Lit 3 `FFD15C`.

```
..JJJJJJJ.I.
.JBBBBBBBIII
.JBDDDDDBJI.
.JBDBBBDBJ..
.JBDBBBBDBJ.
.JBDBBBBBDBJ
.JBDBBBBDBJ.
.JBDBBBDBJ..
.JBDDDDDBJ..
.JBBBBBBBJ..
..JJJJJJJ...
............
```

#### cnt_buy_2 (12 x 12, origin (0, 0))

The buy counter, "just changed": shown for 400 ms after the number changes.

Legend: `B` Paper `F4E8CB`; `C` Paper Shade `D9C9A3`; `I` Lit 1 `FFFBE0`; `J` Lit 3 `FFD15C`; `K` Victory 3 `BF4A4E`.

```
...JJ.JJ..I.
....JJJ..III
...JBBBJ..I.
..JBBBBBJ...
.JBBKKKBBJ..
.JBKKKKKBJ..
JBBKKBKKBBJ.
JBBKKKKKBBJ.
JBBBKKKBBBJ.
.JCBBBBBCJ..
..JJJJJJJ...
............
```

#### cnt_coin_2 (12 x 12, origin (0, 0))

The coin counter, "just changed": shown for 400 ms after the number changes.

Legend: `F` Treasure 3 `DDA43A`; `G` Treasure 5 `5E3A16`; `H` Treasure 2 `F5CD6A`; `I` Lit 1 `FFFBE0`; `J` Lit 3 `FFD15C`.

```
...JJJJJ..I.
..JHHHHFJIII
.JHHFFFFFJI.
JHHFGGGFFFJ.
JHFFGFFFFFJ.
JHFFGGGFFFJ.
JHFFFFFGFFJ.
JHFFGGGFFFJ.
.JFFFFFFFJ..
..JFFFFFJ...
...JJJJJ....
............
```

### 6.5 Points, piles and the lamp

#### vp (8 x 8, origin (0, 0))

The victory point icon: a red shield with a white chevron (scores, the end screen).

Legend: `A` Ink `2A1A1C`; `B` Paper `F4E8CB`; `K` Victory 3 `BF4A4E`; `L` Victory 4 `86303A`.

```
AAAAAAAA
AKKKKKKA
AKBBBBLA
AKKBBKLA
.AKKBLA.
.AKKKLA.
..AKLA..
...AA...
```

#### ico_deck (12 x 12, origin (0, 0))

The deck count label: three backs stacked.

Legend: `A` Ink `2A1A1C`; `D` Back 3 `5E4A3C`; `E` Back 2 `8F7A62`; `F` Back 4 `3F3029`.

```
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
AAAAAAAA....
```

#### ico_discard (12 x 12, origin (0, 0))

The discard count label: face up cards, fanned.

Legend: `A` Ink `2A1A1C`; `B` Paper `F4E8CB`; `C` Paper Shade `D9C9A3`.

```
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
............
```

#### ico_hand (12 x 12, origin (0, 0))

The hand count label: an open hand.

Legend: `A` Ink `2A1A1C`; `B` Paper `F4E8CB`; `C` Paper Shade `D9C9A3`.

```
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
............
```

#### lamp_1 (12 x 12, origin (0, 0))

The turn lamp, frame 1: on the current player's plate.

Legend: `A` Ink `2A1A1C`; `B` Brass 2 `F0D08A`; `C` Brass 3 `C99C52`; `D` Brass 4 `8C6733`; `E` Lit 1 `FFFBE0`; `F` Lit 3 `FFD15C`; `G` Lit 4 `D69A2C`.

```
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
............
```

#### lamp_2 (12 x 12, origin (0, 0))

The turn lamp, frame 2: brighter, four rays of Glow Dim.

Legend: `A` Ink `2A1A1C`; `B` Brass 2 `F0D08A`; `C` Brass 3 `C99C52`; `D` Brass 4 `8C6733`; `E` Lit 1 `FFFBE0`; `F` Lit 3 `FFD15C`; `G` Lit 4 `D69A2C`; `H` Glow Dim `8A6420`.

```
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
............
```

### 6.6 Marks

#### lock (7 x 9, origin (0, 0))

Too expensive: the padlock, on the cost coin of a pile (at card x + 8, y + 48).

Legend: `A` Ink `2A1A1C`; `B` Lock `A6939A`; `C` Brass 3 `C99C52`; `D` Brass 4 `8C6733`.

```
..AAA..
.ABBBA.
.AB.BA.
AAAAAAA
ACCCCDA
ACCACDA
ACCACDA
ADDDDDA
AAAAAAA
```

#### tick (9 x 9, origin (0, 0))

Selected: a tick on a lamp paper tab, at the card's top right (x + 44, y + 3).

Legend: `A` Ink `2A1A1C`; `E` Ink `2A1A1C`; `F` Lit 1 `FFFBE0`.

```
.AAAAAAA.
AFFFFFFEA
AFFFFFAEA
AFFFFAEEA
AEAFAEEFA
AEEAEEFFA
AFEEEFFFA
AFFFFFFFA
.AAAAAAA.
```

#### nope (9 x 9, origin (0, 0))

The cannot mark: shown for 300 ms at the card's top right in place of the tick.

Legend: `A` Ink `2A1A1C`; `D` Danger `E0533F`.

```
.AAAAAAA.
ADDDDDDDA
ADADDDADA
ADDADADDA
ADDDADDDA
ADDADADDA
ADADDDADA
ADDDDDDDA
.AAAAAAA.
```

#### arrow_up (7 x 7, origin (0, 0))

Scroll up (scroll down is this grid upside down).

Legend: `A` Ink `2A1A1C`; `B` Button 1 `F4E8CB`.

```
...A...
..ABA..
.ABBBA.
ABBBBBA
AAABAAA
..ABA..
..AAA..
```

#### close (9 x 9, origin (0, 0))

The close box of a panel (top right, 4 px in).

Legend: `A` Ink `2A1A1C`; `B` Button 1 `F4E8CB`; `C` Button 3 `C7AE7C`.

```
AAAAAAAAA
ABBBBBBCA
ABABBBACA
ABBABACCA
ABBBACCCA
ABBACACCA
ABACCCACA
ABCCCCCCA
AAAAAAAAA
```

### 6.7 The trash

In the trash slot: the empty bin centred in an empty slot at (16, 28) when nothing is trashed, else the top trashed card; the bin with cards is the 24 x 24 icon for the log and the pile viewer's title.

#### trash_empty (24 x 24, origin (0, 0))

The trash, empty (label TRASH under it, count to its right).

Legend: `A` Ink `2A1A1C`; `B` Pic Wood Light `DDA466`; `C` Pic Wood `B06E3E`; `D` Pic Wood Dark `6E4028`; `E` Pic Stone `A39A8C`; `F` Pic Stone Dark `6A625C`.

```
........................
........................
........................
........................
........................
.AAAAAAAAAAAAAAAAAAAAAA.
ABBBBBBBBBBBBBBBBBBBBBAA
AEEEEEEEEEEEEEEEEEEEEEEA
AEEEEEEEEEEEEEEEEEEEEEEA
.AAAAAAAAAAAAAAAAAAAAAA.
..ACCDBCCDBCCDBCCDBCCA..
..ACCDBCCDBCCDBCCDBCCA..
...FFFFFFFFFFFFFFFFFF...
...ACDBCCDBCCDBCCDBCA...
...ACDBCCDBCCDBCCDBCA...
...ACDBCCDBCCDBCCDBCA...
...ACDBCCDBCCDBCCDBCA...
...ACDBCCDBCCDBCCDBCA...
...ACDBCCDBCCDBCCDBCA...
....FFFFFFFFFFFFFFFF....
....ADBCCDBCCDBCCDBA....
....ADBCCDBCCDBCCDBA....
....ADBCCDBCCDBCCDBA....
.....AAAAAAAAAAAAAA.....
```

#### trash_full (24 x 24, origin (0, 0))

The trash with cards in it (any count above 0).

Legend: `A` Ink `2A1A1C`; `B` Pic Wood Light `DDA466`; `C` Pic Wood `B06E3E`; `D` Pic Wood Dark `6E4028`; `E` Pic Stone `A39A8C`; `F` Pic Stone Dark `6A625C`; `G` Paper `F4E8CB`; `H` Paper Shade `D9C9A3`; `I` Victory 3 `BF4A4E`; `J` Treasure 3 `DDA43A`.

```
....AAAAA.AAAAAAAAAA....
...AHGGGGAJJJJAIIIIIA...
...AGGHGGAJJJJAIIIIIA...
...AGGGGGAJJJJAIIIIIA...
...AGGGGGAJJJJAIIIIIA...
.AAAAAAAAAAAAAAAAAAAAAA.
ABBBBBBBBBBBBBBBBBBBBBAA
AEEEEEEEEEEEEEEEEEEEEEEA
AEEEEEEEEEEEEEEEEEEEEEEA
.AAAAAAAAAAAAAAAAAAAAAA.
..ACCDBCCDBCCDBCCDBCCA..
..ACCDBCCDBCCDBCCDBCCA..
...FFFFFFFFFFFFFFFFFF...
...ACDBCCDBCCDBCCDBCA...
...ACDBCCDBCCDBCCDBCA...
...ACDBCCDBCCDBCCDBCA...
...ACDBCCDBCCDBCCDBCA...
...ACDBCCDBCCDBCCDBCA...
...ACDBCCDBCCDBCCDBCA...
....FFFFFFFFFFFFFFFF....
....ADBCCDBCCDBCCDBA....
....ADBCCDBCCDBCCDBA....
....ADBCCDBCCDBCCDBA....
.....AAAAAAAAAAAAAA.....
```

### 6.8 The cursor (12 x 12)

#### cursor_1 (12 x 12, origin (2, 0))

The pointing hand, origin (2, 0) at the finger tip.

Legend: `A` Ink `2A1A1C`; `B` Paper `F4E8CB`; `C` Paper Shade `D9C9A3`.

```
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
...AAAAA....
```

#### cursor_2 (12 x 12, origin (2, 1))

The hand pressed (a click): 1 px lower, fingers curled; 80 ms.

Legend: `A` Ink `2A1A1C`; `B` Paper `F4E8CB`; `C` Paper Shade `D9C9A3`.

```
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
...AAAAA....
```

#### cursor_no_1 (12 x 12, origin (2, 0))

Cannot: the hand with a red no sign, frame 1 (150 ms).

Legend: `A` Ink `2A1A1C`; `B` Paper `F4E8CB`; `C` Paper Shade `D9C9A3`; `D` Danger `E0533F`.

```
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
...AAAAA....
```

#### cursor_no_2 (12 x 12, origin (3, 0))

Cannot, frame 2: shifted 1 px right (the shake: 1, 2, 1, 2, 1 at 50 ms).

Legend: `A` Ink `2A1A1C`; `B` Paper `F4E8CB`; `D` Danger `E0533F`.

```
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
....AAAA....
```

### 6.9 The crown (24 x 24)

#### crown (24 x 24, origin (0, 0))

The winner's crown and laurel: above the winner's portrait on the end screen.

Legend: `1` Treasure 1 `FFF0B8`; `2` Treasure 2 `F5CD6A`; `3` Treasure 3 `DDA43A`; `4` Treasure 4 `A26C24`; `A` Ink `2A1A1C`; `E` Victory 3 `BF4A4E`; `F` Reaction 2 `8FD2B2`; `G` Pic Leaf `7C9A43`; `H` Pic Leaf Light `B5C46A`.

```
........................
........................
........................
............1...........
...........AA...........
..........A24A..........
..AA1A....A24A....AA1A..
.AGHAGA..A2334A..AGAHGA.
.AGA4AA..A2334A..AA4AGA.
..AA24A.A233334A.A24AA..
.AGA234AA233334AA234AGA.
AGHA2332233AE3322334AGGA
AGGA23333333EA333334AGGA
.AAA2333F3333333F334AAA.
AHGA2222222222222222AHGA
AGGA2444444444444444AGGA
.AGA2333333333333334AGA.
AGAA4444444444444444AAGA
GHGGAAAAAAAAAAAAAAAAGHGG
AGGGA..............AGGGA
.AAAA..............AAAA.
AHGGGA............AGGHGA
AGGGGA............AGGGGA
.AAAA..............AAAA.
```

### 6.10 Portraits (24 x 24)

The face sits in a 26 x 26 Ink frame filled with the seat's tone 5. The clothes are the seat row, so a portrait is always in its player's colour. The levels match a personality: **EASY is Mary, cautious; MEDIUM is Rich, greedy; HARD is Brian, scheming** (the default names; the names are editable at setup, the faces go with the level). The thinking frame alternates with the plain one every 400 ms while that player decides, and on your own plate while the game waits for your answer.

#### face_you (24 x 24, origin (0, 0))

Portrait: you: a young merchant in a lapis cap with a feather; a friendly smile.

Legend: `234` tones 2, 3, 4 of the Seat 1 row (`8DB2E4`, `4E7FC8`, `35588F`); `A` Ink `2A1A1C`; `B` White `FFF8E6`; `C` Cheek `E8907A`; `E` Eye `1E1416`; `H` Hair 1 `5A3A24`; `S` Skin 1 `F2C9A0`; `T` Skin 2 `D9A070`.

```
..........AAAA.....BBB..
.......AAA3333AAA.BBB...
......A3333333333BBB....
.....A3333333333BBB.....
....A33333333333BB3A....
....A33333333333333A....
...A2222222222222222A...
...A2222222222222222A...
....AHSSSSSSSSSTTTHA....
.....HSSSSSSSSSTTTH.....
.....ASSSSSSSSSTTTA.....
.....ASSSESSSSETTTA.....
.....ASSSSSSSSSTTTA.....
.....ASSCSSSSSSCTTA.....
......ASSSSSSSSTTA......
......ASSSASSASTTA......
.......ASSSAASSTA.......
........ATTTTTTA........
......AAAATTTTAAAA......
....AA222222222222AA....
...A2233333333333422A...
..A233333333333334442A..
.A23333333333333344442A.
A2333333333333333444442A
```

#### face_you_think (24 x 24, origin (0, 0))

Portrait, thinking: eyes up and a rising thought (while this player decides; 2 frames with the plain one, 400 ms each).

Legend: `234` tones 2, 3, 4 of the Seat 1 row (`8DB2E4`, `4E7FC8`, `35588F`); `A` Ink `2A1A1C`; `B` White `FFF8E6`; `C` Cheek `E8907A`; `E` Eye `1E1416`; `H` Hair 1 `5A3A24`; `S` Skin 1 `F2C9A0`; `T` Skin 2 `D9A070`.

```
..........AAAA.....BBBB.
.......AAA3333AAA.BBB...
......A3333333333BBB.BB.
.....A3333333333BBB.....
....A33333333333BB3BB...
....A33333333333333A....
...A2222222222222222A...
...A2222222222222222A...
....AHSSSSSSSSSTTTHA....
.....HSSSSSSSSSTTTH.....
.....ASSSESSSSETTTA.....
.....ASSSBSSSSBTTTA.....
.....ASSSSSSSSSTTTA.....
.....ASSCSSSSSSCTTA.....
......ASSSSSSSSTTA......
......ASSSASSASTTA......
.......ASSSAASSTA.......
........ATTTTTTA........
......AAAATTTTAAAA......
....AA222222222222AA....
...A2233333333333422A...
..A233333333333334442A..
.A23333333333333344442A.
A2333333333333333444442A
```

#### face_greedy (24 x 24, origin (0, 0))

Portrait: the greedy one (MEDIUM): a big ginger beard, a wide grin, a gold chain with a coin.

Legend: `234` tones 2, 3, 4 of the Seat 2 row (`EC9A78`, `D2643E`, `93432B`); `A` Ink `2A1A1C`; `B` White `FFF8E6`; `C` Cheek `E8907A`; `E` Eye `1E1416`; `H` Hair 3 `D98A3A`; `I` Hair 1 `5A3A24`; `K` Brass 2 `F0D08A`; `M` Treasure 3 `DDA43A`; `S` Skin 4 `B07A52`; `T` Skin 5 `7E5234`.

```
..........AAAA..........
.......AAAHHHHAAA.......
......AHHHHHHHHHHA......
.....AHHHHHHHHHHHHA.....
....AHHHHHHHHHHHHHHA....
...AHHHHHHHHHHHHHHHHA...
...AHHHHHHHHHHHHHHHHA...
....AASSSSSSSSSSTTAA....
....ASSSSSSSSSSSTTTA....
....ASSSSIISSSIITTTA....
....ASSSSSSSSSSSTTTA....
....ASSSSEESSSEETTTA....
....ASSSSSSSSSSSTTTA....
....AHHCHHHHHHHHHCHA....
....AHHHHHHHHHHHHHHA....
....AHHHHAAAAAAAHHHA....
....AHHHHABBBBBAHHHA....
.....AHHHHAAAAAHHHA.....
......AAHHHHHHHHAA......
....AA222222222222AA....
...A223KKK3MM33KKK22A...
..A2333333MMMMK334442A..
.A23333333MMMM33344442A.
A2333333333MM3333444442A
```

#### face_greedy_think (24 x 24, origin (0, 0))

Portrait, thinking: eyes up and a rising thought (while this player decides; 2 frames with the plain one, 400 ms each).

Legend: `234` tones 2, 3, 4 of the Seat 2 row (`EC9A78`, `D2643E`, `93432B`); `A` Ink `2A1A1C`; `B` White `FFF8E6`; `C` Cheek `E8907A`; `E` Eye `1E1416`; `H` Hair 3 `D98A3A`; `I` Hair 1 `5A3A24`; `K` Brass 2 `F0D08A`; `M` Treasure 3 `DDA43A`; `S` Skin 4 `B07A52`; `T` Skin 5 `7E5234`.

```
..........AAAA........B.
.......AAAHHHHAAA.......
......AHHHHHHHHHHA...BB.
.....AHHHHHHHHHHHHA.....
....AHHHHHHHHHHHHHHBB...
...AHHHHHHHHHHHHHHHHA...
...AHHHHHHHHHHHHHHHHA...
....AASSSSSSSSSSTTAA....
....ASSSSSSSSSSSTTTA....
....ASSSSIISSSIITTTA....
....ASSSSEESSSEETTTA....
....ASSSSSSSSSSSTTTA....
....ASSSSSSSSSSSTTTA....
....AHHCHHHHHHHHHCHA....
....AHHHHHHHHHHHHHHA....
....AHHHHAAAAAAAHHHA....
....AHHHHABBBBBAHHHA....
.....AHHHHAAAAAHHHA.....
......AAHHHHHHHHAA......
....AA222222222222AA....
...A223KKK3MM33KKK22A...
..A2333333MMMMK334442A..
.A23333333MMMM33344442A.
A2333333333MM3333444442A
```

#### face_cautious (24 x 24, origin (0, 0))

Portrait: the cautious one (EASY): grey hair in a bun, round spectacles, a small worried mouth.

Legend: `234` tones 2, 3, 4 of the Seat 3 row (`AED58A`, `76AE4E`, `4F7A33`); `A` Ink `2A1A1C`; `E` Eye `1E1416`; `H` Hair 2 `C9C2B4`; `L` Paper Shade `D9C9A3`; `S` Skin 1 `F2C9A0`; `T` Skin 2 `D9A070`.

```
.........AAHHAA.........
........AHHHHHHA........
........AHHHHHHA........
.......AHHHHHHHHA.......
......AHHHHHHHHHHA......
.....AHHHHHHHHHHHHA.....
....AHHHHHHHHHHHHHHA....
....AHHHHHHHHHHHHHHA....
....AHHHHHHHHHHHHHHA....
.....HHSLHSSSLLTTHH.....
.....HSLSSLLLSSLTTH.....
.....HSLESLSLESLTTH.....
.....HSSLLSSSLLTTTH.....
.....HSSSSSSSSSTTTH.....
......ASSSSSSSSTTA......
......ASSSSAASSTTA......
.......ASSSSSSSTA.......
........ATTTTTTA........
......AAAATTTTAAAA......
....AA222222222222AA....
...A2233333333333422A...
..A233333333333334442A..
.A23333333333333344442A.
A2333333333333333444442A
```

#### face_cautious_think (24 x 24, origin (0, 0))

Portrait, thinking: eyes up and a rising thought (while this player decides; 2 frames with the plain one, 400 ms each).

Legend: `234` tones 2, 3, 4 of the Seat 3 row (`AED58A`, `76AE4E`, `4F7A33`); `A` Ink `2A1A1C`; `B` White `FFF8E6`; `E` Eye `1E1416`; `H` Hair 2 `C9C2B4`; `L` Paper Shade `D9C9A3`; `S` Skin 1 `F2C9A0`; `T` Skin 2 `D9A070`.

```
.........AAHHAA.......B.
........AHHHHHHA........
........AHHHHHHA.....BB.
.......AHHHHHHHHA.......
......AHHHHHHHHHHA.BB...
.....AHHHHHHHHHHHHA.....
....AHHHHHHHHHHHHHHA....
....AHHHHHHHHHHHHHHA....
....AHHHHHHHHHHHHHHA....
.....HHSLHSSSLLTTHH.....
.....HSLESLLLESLTTH.....
.....HSLSSLSLSSLTTH.....
.....HSSLLSSSLLTTTH.....
.....HSSSSSSSSSTTTH.....
......ASSSSSSSSTTA......
......ASSSSAASSTTA......
.......ASSSSSSSTA.......
........ATTTTTTA........
......AAAATTTTAAAA......
....AA222222222222AA....
...A2233333333333422A...
..A233333333333334442A..
.A23333333333333344442A.
A2333333333333333444442A
```

#### face_scheming (24 x 24, origin (0, 0))

Portrait: the schemer (HARD): a plum hood, a widow's peak, one eyebrow raised, a thin moustache.

Legend: `234` tones 2, 3, 4 of the Seat 4 row (`C79CD6`, `9A62AE`, `6B4279`); `A` Ink `2A1A1C`; `B` White `FFF8E6`; `E` Eye `1E1416`; `H` Hair 4 `2E2226`; `I` Hair 4 `2E2226`; `S` Skin 4 `B07A52`; `T` Skin 5 `7E5234`.

```
.......AA344444AA.......
......A3334444444A......
.....A333344444444A.....
....A333334HH444444A....
...A33333SHHHHS44444A...
...A3333SHHHHHHT4444A...
..A3333AHHHHHHHHA4444A..
..A333AHSSSSSSSAHA444A..
..A333ASSSSSSSATAA444A..
..A333ASAAASSSSTTA444A..
..A333ASSSSSSSSTTA444A..
..A33AASBESSSSBETAA44A..
..A44AASSSSSSSSTTAA44A..
..A444ASSSSSSSSTTA444A..
..A444ASSIIIIIIITA444A..
..A444AAISSSSSATIA444A..
...A44AASSSAAASTAA44A...
...A444AATTTTTTAA444A...
....A444AATTTTAA444A....
....AA444222222444AA....
...A2233333333333422A...
..A233333333333334442A..
.A23333333333333344442A.
A2333333333333333444442A
```

#### face_scheming_think (24 x 24, origin (0, 0))

Portrait, thinking: eyes up and a rising thought (while this player decides; 2 frames with the plain one, 400 ms each).

Legend: `234` tones 2, 3, 4 of the Seat 4 row (`C79CD6`, `9A62AE`, `6B4279`); `A` Ink `2A1A1C`; `B` White `FFF8E6`; `E` Eye `1E1416`; `H` Hair 4 `2E2226`; `I` Hair 4 `2E2226`; `S` Skin 4 `B07A52`; `T` Skin 5 `7E5234`.

```
.......AA344444AA.....B.
......A3334444444A......
.....A333344444444A..BB.
....A333334HH444444A....
...A33333SHHHHS4444BB...
...A3333SHHHHHHT4444A...
..A3333AHHHHHHHHA4444A..
..A333AHSSSSSSSAHA444A..
..A333ASSSSSSSATAA444A..
..A333ASAAASSSSTTA444A..
..A333ASBESSSSBETA444A..
..A33AASSSSSSSSTTAA44A..
..A44AASSSSSSSSTTAA44A..
..A444ASSSSSSSSTTA444A..
..A444ASSIIIIIIITA444A..
..A444AAISSSSSATIA444A..
...A44AASSSAAASTAA44A...
...A444AATTTTTTAA444A...
....A444AATTTTAA444A....
....AA444222222444AA....
...A2233333333333422A...
..A233333333333334442A..
.A23333333333333344442A.
A2333333333333333444442A
```

## 7. Panels, buttons, plates, the status bar

### 7.1 Panel
Fill Panel 3. Outline Ink, then a 1 px Panel 1 light on the inside top and left and Panel 5 on the inside bottom and right. A titled panel has a title strip: Panel 2, 11 px tall at (2, 2), a Panel 5 line under it, the title in 3 x 5 Brass 2 at (6, 5). A **modal dialog** sits over a 50 percent checker of Desk Dark on everything outside it (phase: `(x + y) mod 2 = 0`), with its own checker shadow 4 px right and down. A close box (`close`) goes 4 px in from the top right, over the title strip.

### 7.2 Buttons (any size, 4 states)
| State | Face | Edges | Label |
|---|---|---|---|
| normal | Button 2 (primary: Lit 3) | Ink outline; tone 1 top and left; tone 4 bottom and right; a Desk Dark row under the button | Ink, 5 x 7 centred |
| hover | Button 1 (primary: Lit 2) | outline Lit 3 instead of Ink | Ink |
| pressed | tone 3 | Ink outline; tone 4 top and left (pushed in); no shadow row | Ink, 1 px right and down |
| disabled | Panel 2 | Ink outline, Panel 1 and Panel 4 edges, no shadow row | Text Dim |

Standard sizes: 124 x 18 and 124 x 19 on the status bar, 112 x 20 in the right column, 120 to 180 x 24 in dialogs, 200 x 40 with a 2x label for START GAME. The **main button** is the only primary button on a screen.

### 7.3 The player plate (196 x 40)
| Part | Where (from the plate's top left) | How |
|---|---|---|
| plate | (0, 0) 196 x 40 | a panel; Panel 2 fill when viewed, else Panel 3 |
| seat strip | x 1 to 4, full height | tones 2, 3, 3, 4 of the seat row |
| portrait | frame (8, 7) 26 x 26, face at (9, 8) | Ink frame on seat tone 5; the thinking face while deciding |
| name | (40, 7) | 5 x 7, up to 12 letters; Text, Text Hi for the current player |
| score | right edge at x 189, row 5 | 5 x 7 at 2x, Text (Text Warn if negative); the `vp` shield 11 px before it at row 8 |
| counts | hand at (40, 22), deck at (80, 22), discard at (120, 22) | the 12 x 12 icons, the number 5 x 7 at icon x + 14, row 25, Text Dim (Text when viewed) |
| current turn |  | a 1 px Lit 3 ring on the edge and a Lit 4 ring 1 px outside it; `lamp_1` / `lamp_2` at (178, 24), 500 ms each. **Mark: the lamp** |
| viewed |  | a 4 x 9 seat coloured tab pointing in at (-4, 15), and the lighter fill. **Mark: the tab** |
| waiting for an answer |  | a dashed Lit 1 ring 1 px outside (3 on, 3 off) and the thinking face. **Mark: the dashes** |

Your turn and the others' differ by more than colour: the lamp moves to the current plate, a banner names the player at the start of each turn (section 10), the status bar starts with the player's name when it is not you, and your buttons turn disabled.

### 7.4 The status bar and the phase tracker
The bar is a panel at (148, 196) 644 x 48 and reads as a sentence: `[action] 1 ACTION | [buy] 1 BUY | [coin] 0`. Each counter is its 12 x 12 icon at row 201, the number 5 x 7 at 2x at row 200 (Text; the coin number Text Hi), then the word at 1x in Text Dim at row 207, then a 1 x 11 Panel 1 rule 8 px after the word. On another player's turn their name in Text Hi goes first. The **hint line** is row 227: a 5 x 5 Ink square with a 3 x 3 Lit 3 dot at (156, 228), then the sentence at x 166 (Text; Text Hi when it asks a question; Text Warn for a cannot reason, which shows 2 s and then returns).

**Phase chips** (60 x 13) at (456, 201), (520, 201), (584, 201) with a 3 x 5 `>` between them. lit: Ink outline, Lit 3 face with a Lit 1 top row and a Lit 4 bottom row, a 3 x 3 Ink dot before the word, Ink word. unlit: Panel 2 face, Text Dim word. done: Panel 4 face, Text Dim word struck through by a 1 px line. **The mark is the dot and the strike**, not only the colour.

## 8. Screens (final positions, the canvas is 800 x 480)

### 8.1 The backdrop (baked once per screen)
Fill Desk. Grain: for each row y, streaks start at x = -(h(y, 7) mod 90) and step by length + 10, where length = 30 + h(x, y) mod 120 and h(a, b) = (a * 73856093 xor b * 19349663) and 65535; a streak is Desk Grain when h(y, x) mod 3 = 0, a third as long in Desk Dark when h(y, x) mod 11 = 0, else nothing. Rows 0 and 479 Desk Dark. **Mats** (tooled leather): the supply mat is the L of (4, 4) 466 x 192 and (4, 196) 136 x 182; your mat is (4, 380) 792 x 96. A mat is Mat, with Mat Light on its top and left edge pixels, Desk Dark on its bottom and right, and a Mat Stud dot where (x + y) mod 4 = 0 on the ring 3 px inside the edge.

### 8.2 The table
| Thing | Top left | Notes |
|---|---|---|
| COPPER pile | (8, 16) | table card; badge at (x + 58, y - 4) |
| ESTATE pile | (72, 16) | table card; badge at (x + 58, y - 4) |
| SILVER pile | (8, 108) | table card; badge at (x + 58, y - 4) |
| DUCHY pile | (72, 108) | table card; badge at (x + 58, y - 4) |
| GOLD pile | (8, 200) | table card; badge at (x + 58, y - 4) |
| PROVINCE pile | (72, 200) | table card; badge at (x + 58, y - 4) |
| CURSE pile | (40, 292) | table card; badge at (x + 58, y - 4) |
| kingdom pile 1 (CELLAR in the preview) | (148, 16) | sorted by cost, then name, left to right, top row first |
| kingdom pile 2 (MOAT in the preview) | (212, 16) | sorted by cost, then name, left to right, top row first |
| kingdom pile 3 (VILLAGE in the preview) | (276, 16) | sorted by cost, then name, left to right, top row first |
| kingdom pile 4 (WOODCUTTER in the preview) | (340, 16) | sorted by cost, then name, left to right, top row first |
| kingdom pile 5 (WORKSHOP in the preview) | (404, 16) | sorted by cost, then name, left to right, top row first |
| kingdom pile 6 (SMITHY in the preview) | (148, 108) | sorted by cost, then name, left to right, top row first |
| kingdom pile 7 (MILITIA in the preview) | (212, 108) | sorted by cost, then name, left to right, top row first |
| kingdom pile 8 (REMODEL in the preview) | (276, 108) | sorted by cost, then name, left to right, top row first |
| kingdom pile 9 (MARKET in the preview) | (340, 108) | sorted by cost, then name, left to right, top row first |
| kingdom pile 10 (COUNCIL ROOM in the preview) | (404, 108) | sorted by cost, then name, left to right, top row first |
| player plates 1 to 4 | (476, 8), (476, 52), (476, 96), (476, 140) | 196 x 40; seat order; unused plates absent, the rest do not move |
| trash | (728, 16) | a pile slot; TRASH in 3 x 5 Text Dim at (747, 104); click: the pile viewer |
| CARDS IN SUPPLY | (680, 120) 112 x 20 | button (key D) |
| HELP AND RULES | (680, 146) 112 x 20 | button (key H) |
| status bar | (148, 196) 644 x 48 | 7.4 |
| AUTOPLAY TREASURES | (664, 200) 124 x 18 | button (key T), above the main button |
| main button | (664, 221) 124 x 19 | primary: END ACTIONS in the action phase, END BUYS in the buy phase (key E) |
| in play | (148, 252) 412 x 120 | titled panel IN PLAY (IN PLAY: RICH when viewing Rich); cards at x 156 + 60 i, y 270; more than 6 overlap evenly to x 496 |
| log | (568, 252) 224 x 120 | titled panel LOG; 8 lines at (582, 270 + 12 i), newest at the bottom in Text, older Text Dim, gains Text Good, attacks Text Warn, turn lines Brass 2; a 5 x 5 seat bullet at (574, line + 1); `arrow_up` at (781, 255); the wheel scrolls back |
| DECK / DISCARD labels | (10, 384), (74, 384) | 3 x 5 Text Dim |
| deck | (8, 392) | a stack of backs in the viewed player's seat row, count badge |
| discard | (72, 392) | face up top card, stack edges in seat tone 4, count badge |
| hand | x 148 + 64 i, y 392 | 10 cards at pitch 64; 11 or more overlap evenly: pitch = (644 - 4 - 56) / (n - 1), so 12 cards are 53 px apart and 20 are 30 px apart (the title strip and cost still show); a raised card is drawn last |
| zoom card | right spot (660, 196), left spot (12, 196) | a hovered card whose centre is left of x 400 zooms in the right spot (over the buttons and log), any other in the left spot; 250 ms after the pointer rests, at once on a right click, gone when the pointer leaves |

### 8.3 The table, a computer's turn, and viewing another player
- The current player's plate has the lamp; the status bar starts with their name; AUTOPLAY and the main button are disabled; the hint line reads `RICH IS BUYING...` in Text Dim.
- By default the view **follows the current player** during a computer turn and returns to you at your turn (a setting could pin it to you). Clicking any plate views that player.
- When an opponent is viewed: the in play panel is theirs (`IN PLAY: RICH`), the deck and discard are theirs in their seat colour, their hand is face down at the hand positions (seat backs, a count only), a seat ribbon at (284, 412) reads `VIEWING RICH` (5 x 7 at 2x, Seat text colour, 24 px wider than the text, Ink outline, tone 2 top, tone 4 bottom) with `HAND: 2 CARDS, FACE DOWN` under it at row 438, and a button `BACK TO YOUR HAND (5)` at (600, 438) 188 x 24. **Your hand is never shown dimmed under theirs**: it is tucked away behind that button.
- When it is a computer's turn and you view yourself, your cards keep their places, not raised, with no rings (nothing is playable); a click on them gives the cannot response with `WAIT FOR RICH TO FINISH`.

### 8.4 Dialogs
| Dialog | Layout |
|---|---|
| pick from hand (Cellar, Remodel, Militia's discard) | the table above row 380 dimmed; panel (148, 188) 644 x 188; the asking card as a zoom at (154, 194) with its checker shadow; title 2x Text Hi at (296, 198) (Text Warn when it is an attack on you); the question at 1x Text rows 222 and 234; the how at row 252 Text Dim; PICKED, the count at 3x Text Hi at (340, 274), `OF 0 TO 6` after it; buttons at row 336, 24 tall: the primary names the result (`DISCARD 2, DRAW 2`), then NONE or CANCEL if allowed, UNDO PICKS. The hand stays bright and clickable; picked cards are selected (raised 8, tick); cards that cannot be picked are under the checker |
| discard down to 3 | the same, with the attack card, `RICH PLAYS MILITIA` in Text Warn, `PICKED 1 OF 2`, the primary disabled until the count is right and `PICK 1 MORE` beside it |
| pick from supply (Workshop, Remodel's gain) | no panel over the table: the status bar becomes the question (Panel 2 fill, the type icon at (156, 203), `WORKSHOP: GAIN A CARD COSTING UP TO [coin] 4` in Text Hi, the how under it); legal piles are affordable (ring), others cannot choose (checker); your hand is under the checker; the main button names the hovered pile (`GAIN SMITHY`) |
| choose an option | centred panel (200, 150) 400 x 160 with a title; the question at (220, 180); 2 big buttons 172 x 56 with 2x labels at (220, 220) and (408, 220); 3 options: 3 buttons 112 x 56 at x 216, 344, 472; the keys under them in 3 x 5 |
| react | panel (120, 64) 560 x 300 titled AN ATTACK; the attack zoom at (136, 88), your reaction zoom at (536, 88); 5 Text Warn chevrons from one to the other at row 170; `RICH PLAYS` / `MILITIA` (2x Text Warn) and the question between them; SHOW MOAT (primary) and NO, 248 x 40, 2x labels, at row 304 |
| pile viewer (trash, a discard) | panel (80, 48) 640 x 384, title `THE TRASH: 12 CARDS, CHEAPEST FIRST`; table cards at (100 + 68 i, 76 + 96 j), 9 a row, 3 rows; a scroll bar on the right (`arrow_up`, a 3 px Panel 4 track with a Brass 3 thumb, the arrow upside down at the bottom); CLOSE (primary) at (588, 398) 112 x 24; the close box |

### 8.5 Other screens
| Screen | Layout |
|---|---|
| title | backdrop without mats; a pool of lamp light (checker rings of Desk Grain, Mat and Mat Light, ellipses twice as wide as tall, radii 250, 190, 130 round (400, 150)); a madder ribbon 56 px wider than the title at y 84, 40 tall, with swallowtail tails 12 px long behind it; the title (TITLE_TEXT) at 3x in a Treasure 1 to 3 gradient with an Ink outline and an Ink shadow 2 px down right, centred, row 95; the tag line 1x Text, row 136; the deal (section 10); `CLICK OR PRESS SPACE TO PLAY` 2x Text Hi row 404, blinking 600 ms on, 400 ms off; the controls 1x Text Dim row 430; `PROGRIDDLE ARCADE` 3 x 5 Text Dim row 466 |
| setup | heading `NEW GAME` 2x row 12; PLAYERS panel (16, 40) 372 x 300: OPPONENTS chips 1, 2, 3; a row 356 x 54 per seat at y 84 + 62 i with the seat strip, the face, the name field (paper, Ink line, caret), the level chips EASY / MEDIUM / HARD and the personality word, a close box to remove; KINGDOM panel (400, 40) 384 x 300: preset chips FIRST GAME, MARKET DAY, HARD TIMES, RANDOM, the 10 cards at (414 + 72 i, 86 + 100 j), a one line description, CARDS IN SUPPLY and SHUFFLE (for RANDOM); a pace panel (16, 352) 768 x 40: COMPUTER PACE SLOW / NORMAL / FAST / INSTANT and ANIMATION FULL / SHORT / OFF; BACK (16, 420) 120 x 28; START GAME (584, 412) 200 x 40 primary, 2x label |
| cards in supply | heading 2x Text Hi row 10, a line Text Dim row 28; zoom cards at (48 + 144 i, 40 + 188 j) with checker shadows; SHOW BASIC CARDS (48, 424) 160 x 24 (the same screen with the 7 basic cards: 5 in the top row, 2 under, the same positions); a Text Dim line at (220, 432); BACK primary (632, 424) 120 x 24 |
| end | panel (120, 40) 560 x 400; `THE GAME IS OVER` 2x Text Hi; why it ended, Text Dim; column heads in 3 x 5 at row 96: PROVINCE, DUCHY, ESTATE, CURSE, OTHER at x 344 + 56 i, POINTS at 612; a row per player, best first, at y 110 + 72 i, 544 x 64: Panel 4 (the winner: Panel 2 with the Lit ring), seat strip, the face at 2x in a 52 px frame, the name 2x, WINNER / SECOND / THIRD / FOURTH, the counts 2x, the total 3x right aligned at x 660 with the shield; the crown above the winner's face; a tie lights every tied row and says WINNER on each; SEE DECKS, PLAY AGAIN (primary), MAIN MENU at row 404 |
| help | `HOW A TURN GOES` 2x; three panels 240 x 200 at x 24, 280, 536: the phase chip, an icon, 4 or 5 lines; `>` in Lit 3 between them; CONTROLS panel (24, 252) 752 x 168: key in Text Hi, what it does in Text, two columns; the end rule in Text Dim row 432; BACK |
| paused | the table dimmed; panel (280, 120) 240 x 224; `PAUSED` 2x; RESUME (primary), HELP AND RULES, CARDS IN SUPPLY, NEW GAME, QUIT TO ARCADE, 192 x 24, 34 px apart |

## 9. Motion (timings and easing)

Ease out = fast start, slow land (t' = 1 - (1 - t)^2); overshoot = ease out to 104 percent, then back to 100 in the last fifth; snap = no tween. Every time is scaled by the animation setting; the computer pace setting only changes the pauses between computer steps (SLOW 900 ms, NORMAL 500, FAST 250, INSTANT 0).

| Move | Frames / time | Easing | Pixels and notes |
|---|---|---|---|
| card from hand to play | 150 ms (9 frames) | ease out | straight line; 2 trail lines (2 px wide, Glow Dim then Mat Light) behind it for the middle 4 frames; on landing it dips 1 px for 1 frame and its shadow returns |
| draw (deck to hand) | 5 flip frames of 40 ms while it travels 160 ms | ease out | the flip is a horizontal squash of the back to 60, 15 percent, an Ink line, then the face at 60 and 100 percent |
| hand closes up / opens | 120 ms | ease out | every card moves to its new x |
| raise (playable, hover, selected) | 60 ms | snap at 1x, ease out at 2x | 2, 4 or 8 px |
| buy: card to your discard | 3 sparkle frames of 70 ms, then 200 ms flight | ease out | a copy of the top card flies from the pile to the discard, its shadow under it |
| gain from an effect | as buy | ease out | to the discard (or the hand if the rule says) |
| shuffle | 4 frames of 60 ms, played twice | snap | the discard pile moves onto the deck, then the riffle (section 10) |
| cleanup | 180 ms | ease out | play area and hand slide to the discard together, 20 ms apart, then the draw of 5 |
| zoom appear | 2 frames: 50 percent checker of the card, then the card | snap |  |
| dialog open | 100 ms | overshoot | the panel grows from its centre in 3 steps (50, 90, 100 percent of its size, Panel 3 only), then the contents appear |
| computer step | pace pause, then the move |  | one card at a time; the log line appears when the move lands |

## 10. Effects

Kept: all of the brief's list, each a handful of frames. Dropped: the glow shimmer on playable cards (a moving sparkle on 6 cards is noise during long sessions; the steady ring and the lift are clearer). Added: the cannot shake, the coin roll, a 1 px dip on landing. At most 40 particles at once.

| Effect | Recipe |
|---|---|
| 1 draw flip | section 9; 5 frames at 40 ms |
| 2 play slide | section 9 |
| 3 shuffle | four seat backs, 2 px apart, the halves split 8 then 12 px left and right and lifted 6, 4, 2 px; frame 3 at 4 px; frame 4 squared up; 60 ms each; the deck badge counts up at the end |
| 4 buy sparkle | a 4 point star of Lit 1 with Lit 3 tips on the pile's picture centre, arms 3, 6, 9 px with diagonals of half that, 70 ms each; then the flight |
| 5 trash crumble | the card is cut into 4 x 4 blocks; frames of 60 ms remove 0, 40, 140, 280 blocks (a seeded order) and each removed block falls as a 2 px (or 2 x 2) bit of its own colour, 0, 3, 7, 12 px below where it was; the first frame has 10 Danger cracks; at most 40 bits drawn; the trash count goes up at the end |
| 6 curse puff | a ring of 12 grey (Pic Stone, Pic Stone Light) 5 px puffs at radius 8, 18, 26 px, turning 10 degrees a frame, 80 ms each; the Curse card is drawn inside on the last frame, then flies to the discard |
| 7 pile out | the last card leaves, the slot shows Paper Light for 80 ms, then the empty slot with a Danger ring for 400 ms; the badge 0; if this makes the third empty pile, the end screen follows after 800 ms |
| 8 new turn banner | a band 360 x 20 in the seat row (tone 2 top row) swipes in from the left over 120 ms (ease out), holds 500 ms with `RICH, TURN 6` or `YOUR TURN` at 2x in the seat text colour, swipes out to the right in 120 ms; centred on row 300 |
| 9 cannot | the card shakes x +2, -2, +1, -1, 0 at 40 ms a step with a Danger ring and the `nope` mark for 300 ms; the cursor shows `cursor_no_1` / `_2`; the hint line shows the reason in Text Warn for 2 s |
| 10 coin roll | the old number slides up and out and the new one in from below over 3 frames (40 ms each), clipped to the number's 14 px box; the counter's "just changed" frame shows for 400 ms |
| 11 winner burst | 40 confetti bits (single pixels and 2 px lines in Confetti 1 to 4) fall from the top of the end panel at 1 to 3 px a frame, swaying 1 px every 4 frames, for 3 s; the crown drops in from 20 px above in 200 ms with overshoot |
| 12 title deal | 5 table cards dealt from the deck at (372, 300) to the fan at (244 + 64 i, 176 + 6 |i - 2|), 200 ms each, 120 ms apart, ease out, each flipping on the way; then the title glint: a 2 px diagonal Lit 1 line sweeps across the title letters in 400 ms every 4 s. About 9000 pixels change per frame while dealing, none after |

## 11. Later screens, so the style covers them

### 11.1 Other things
- **Duration cards** (stay out a turn): an Action frame whose foot pattern is a row of small hourglasses (tone 4) and whose band ends are clipped like a bookmark; on the table they sit in a second row of the play area, behind the in play cards, raised 2 px, with a 3 x 5 `NEXT TURN` label; a new type icon: an hourglass.
- **Split piles** (two cards in one pile): the slot shows the top card with a diagonal tab of the second card's frame colour at its top right, the badge counts both.
- **Cards outside the supply**: drawn in the same frames, shown in a small strip above the trash with a `NOT IN SUPPLY` label, never with a cost badge highlight.
- **11 or 12 kingdom piles**: the kingdom grid becomes 6 by 2 at pitch 52 (cards overlap by 4 px on their right edge, the badge stays readable), and the plates column shrinks to 172 px wide (the hand, deck and discard counts move to 3 x 5).
- **Game history**: the log panel opens to a full screen panel (80, 48) 640 x 384 with turns as Brass 2 heading lines and the seat bullets, scrolled with the wheel and the arrows.
- **Statistics**: a panel with a row per opponent face: games, wins, best score, a 3 x 5 bar of wins in their seat colour.

## 12. Checks

- Sprite check (run by the generator): every sprite fits its size, every letter is in its legend, no legend has more than 16 colours, every frame and picture has its exact size and only its legend's letters: **passed**.
- Text reads at 1x: every screen preview was checked at 1x; the smallest text is the 3 x 5 font on paper (Ink on Paper 13.7 to 1).
- Types differ by corners, band ends, foot and icon; playable by lift, not playable by a dimmed picture, too expensive by a padlock, selected by a tick, your turn by the lamp, the banner and the disabled buttons. See the colour check.
- Counts and costs are on every pile without hovering; an empty pile is a dashed outline with EMPTY and a 0.
- The hand works with 10 cards without overlap and to 20 with overlap.
- No full screen change per frame: the most is the title deal (about 9000 pixels).
- The pictures and frames are my own.

Contrast of text on its backgrounds (WCAG ratio):

| Text | On | Ratio |
|---|---|---|
| Text | Panel 3 | 11.5 |
| Text Dim | Panel 3 | 5.4 |
| Text Hi | Panel 3 | 9.8 |
| Text Warn | Panel 3 | 5.5 |
| Text Good | Panel 3 | 8.8 |
| Text | Panel 2 | 9.5 |
| Text Dim | Panel 2 | 4.5 |
| Text Dim | Mat | 5.7 |
| Text Dim | Desk | 6.6 |
| Text Hi | Desk | 12.1 |
| Ink | Paper | 13.7 |
| Ink | Lit 3 | 11.5 |
| Ink | Button 2 | 10.8 |
| Text Dim | Panel 2 | 4.5 |
| Paper | Treasure 3 | 1.8 |
| Paper | Victory 3 | 4.0 |
| Paper | Action 3 | 2.7 |
| Paper | Attack 3 | 4.4 |
| Paper | Reaction 3 | 2.4 |
| Paper | Curse 3 | 3.0 |
| Ink | Treasure 3 | 7.5 |
| Text | Badge | 14.5 |
| Text Warn | Badge | 7.0 |
| Paper | Seat 1 3 | 3.3 |
| Paper | Seat 2 3 | 3.1 |
| Paper | Seat 3 3 | 2.2 |
| Paper | Seat 4 3 | 3.6 |
| Slot | Mat | 2.0 |
| Brass 2 | Panel 2 | 7.9 |

Paper on the light type bands is low (Treasure 1.8, Reaction 2.4, Action 2.7), which is why the type word there is Ink (7.5, 5.8, 4.2). Slot on Mat (2.0) is low on purpose: an empty pile should recede; the badge 0 and EMPTY carry it.

## 13. Decisions, ambiguities, critique

### 13.1 What I decided for you (and where the brief was open or unclear)
- **Canvas 800 x 480 at 2x** instead of 640 x 400 (section 0). Nothing in the rules changes.
- **The player plate is 196 x 40**, not about 96 x 24: a 12 letter name, a 2x score, three counts and a 24 px face do not fit in 96 x 24.
- **Levels and faces**: the brief ties the personalities to the levels (cautious, greedy, scheming); the plan names a "Cautious" brain as one of the harder ones. I mapped EASY to cautious Mary, MEDIUM to greedy Rich, HARD to scheming Brian. If the cautious brain is the hard one, swap the faces, nothing else changes.
- **Button words**: the brief says both PLAY ALL TREASURE and AUTOPLAY TREASURES, and both END TURN and END ACTIONS / END BUYS. I used AUTOPLAY TREASURES and the phase labels (the main button says what it ends).
- **The glance line** on table cards (4.5) is my addition. If you would rather keep the table cards to the brief's letter, leave the strip with the cost coin only.
- **The rules wording** on the zoom cards is placeholder text for layout (6 lines at most, 18 letters a line); you write the final text.
- **The game's name** comes from a text constant; the preview shows HEARTHOLD as a suggestion.
- **The view follows the current player** during computer turns (8.3); say if you want it to stay on the human.
- **No rule change is needed.**

### 13.2 My three weakest points, and what I would do next
- **The interior pictures at table size** (Cellar, Workshop, Smithy, Council Room) sit on dark planks and are busier than the outdoor ones; at 1x they read, but not at a glance from across the screen. Next: give each interior a flat lighter wall behind the one object and drop the plank lines at table size.
- **Action, Reaction and Curse frames are close in deuteranopia** (blue, teal and olive turn into similar greys and beiges). Shape and icon carry them, but I would push the luminance further apart (Reaction lighter, Curse darker) and check again.
- **The fixed zoom spots cover the buttons or the lower fixed piles** while a card is hovered. A hover is short, but a player who rests the pointer on a card and then reaches for END ACTIONS may find it covered for 250 ms. Next: hide the zoom as soon as the pointer moves 4 px off the card, and try a third spot over the log only.
