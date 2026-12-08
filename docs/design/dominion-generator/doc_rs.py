"""Section 14 of dominion-art.md: Rising Sun. Called by doc.py after section 13, with doc.py's writers, so the classic sections
above it are written exactly as before."""
from palette import TONE, TONE_NOTE, NAMED, RS_ROWS
import frames as F
import pictures as P
import ui_rs as R
import draw_rs as DR
import scene_rs as SR
import extra_rs as XR
import check

PICS = {
    'Alley': 'a narrow lane between dark wooden walls, two lit windows, a red lantern, a stepping stone path to a pale gap',
    'Aristocrat': 'a noble in a tall black hat and a white and red robe, holding a fan, before gold screens',
    'Artist': 'a scroll painting of a mountain on the wall, a brush on a stand and an ink stone on a low desk',
    'Change': 'an abacus on the wall, a paper bill with a red seal and a pile of holed coins',
    'Craftsman': 'two sleeved hands coming in from the sides, shaping a clay pot on a wheel',
    'Daimyo': 'a lord seated on a dais in blue and red, a fan in hand, two banners with crests',
    'Fishmonger': 'a big silver fish on a counter, a knife standing by it, a coin, a night strip above',
    'GoldMine': 'a timbered mine mouth in a grey hill, gold nuggets and a pick',
    'ImperialEnvoy': 'a rider in blue on a road carrying a red banner and a sealed letter, a snowy peak behind',
    'Kitsune': 'a white fox with three tails ending in flame tips, blue fox fire floating round it, at night',
    'Litter': 'a closed carried chair with a red curtain on its poles, two bearers in straw hats',
    'MountainShrine': 'a red shrine gate and steps at the foot of a snowy mountain, two small pines',
    'Ninja': 'a figure in black leaping across a full moon over a roof at night',
    'Poet': 'poem slips hung on a blossoming branch, a crescent moon, a brush',
    'Rice': 'straw rice bales piled on red, a bundle of rice stalks, two stars',
    'RiceBroker': 'bales and a measure of rice on a counter, a ledger and coins',
    'RiverShrine': 'a red gate standing in the river, a small house on stilts beside it',
    'Riverboat': 'a flat river boat with a little roofed cabin and a pole, green hills',
    'Ronin': 'a lone figure in a straw hat and dark coat, a sword, a bent pine, a dusk field',
    'RootCellar': 'a cellar door in a grassy bank with roots hung inside, two baskets of roots',
    'RusticVillage': 'two thatched houses by a stream, a waterwheel',
    'Samurai': 'armour on a stand: a helmet with a gold crest and blue laced plates, a sword',
    'SnakeWitch': 'a green snake twined round a staff hung with a paper charm, a bowl of herbs, at night',
    'Tanuki': 'a round raccoon dog with a straw hat and a sake flask, on a grassy hill',
    'TeaHouse': 'an iron kettle steaming by a paper screen, two green cups, a red lantern',
    'Artisan': 'a carved figure on a workbench, chisels on the wall, shavings',
    'Harbinger': 'a crow on a signpost at a crossroads, a dusk sky',
    'Merchant': 'a handcart with sacks and a box, a hanging sign',
    'Poacher': 'a bow and a wood toned sack by a snare in a bamboo grove',
    'Amass': 'a pyramid of white rice cakes with a red stripe, a gold light above',
    'Asceticism': 'an empty room: one bowl, one candle, a staff against the wall',
    'Continue': 'a waterwheel turning beside a white house, a curved arrow round the wheel',
    'Credit': 'a promissory paper with a red seal pinned to the wall, a counting stick, a coin',
    'Foresight': 'a lighthouse on a headland sweeping its beam over the sea at night, a far sail',
    'Gather': 'a fish trap of netting lifted from the water with a red fish in it',
    'Kintsugi': 'a dark bowl mended with gold seams, on a red cloth',
    'Practice': 'a straw training post and a wooden staff on a sandy yard',
    'ReceiveTribute': 'wrapped gifts and a gourd on a red stand before a wooden wall',
    'SeaTrade': 'two sailing junks, one with a red ribbed sail, on a blue sea',
    'ApproachingArmy': 'a line of tall banners coming over a green rise at dawn, one figure in front',
    'BidingTime': 'a white heron standing still in reeds in shallow water',
    'Bureaucracy': 'pigeonholes stacked with rolled papers above a desk, a red seal',
    'DivineWind': 'a spiral typhoon over a dark sky, a pine bent on a rock, the sea below',
    'Enlightenment': 'a stone figure seated in a ring of light, a halo, on a still pond',
    'FlourishingTrade': 'three market stalls under bunting and round lanterns, shoppers',
    'GoodHarvest': 'golden terraced fields with rice stooks',
    'GreatLeader': 'a figure on a green hill holding a red flag with a gold ring',
    'Growth': 'rice seedlings standing in a flooded paddy, a rising sun over the hills',
    'HarshWinter': 'a farmhouse under thick snow, snow on the ground',
    'KindEmperor': 'an open hand offering a small gift, red rays behind',
    'Panic': 'figures running from burning roofs at night',
    'Progress': 'a five storey pagoda rising against the sky',
    'RapidExpansion': 'new houses going up in a row, one still a frame of beams',
    'Sickness': 'a sickroom: a figure under a blue quilt, a medicine pot steaming, a paper screen',
}


def section(P_, para, table, block, spr_block, FR_LEGEND):
    P_('## 14. Rising Sun')
    P_('')
    para('My answer to `dominion-risingsun-art-brief.md`. Rising Sun is a second variant of the same game: same desk, same cards, same rules of light, ink and spacing (section 1), plus the new types, Events, Prophecies, Debt and Shadow cards. **The classic game does not change by one pixel**: every classic sprite, frame, list and position above is as it was, the new things live in their own lists, and a classic game never draws anything from this section (I checked it: the classic previews come out pixel for pixel as before, and sections 0 to 13 differ only in the colour count and the new rows of 2.1 and 2.2).')
    para('All 54 pictures, the six new frames, the icons, the Debt and Sun tokens and the Shadow back are my own. Nothing traces or echoes the published expansion\'s illustrations, frames, symbols, layout of the card face or colours: the six new type colours were picked from the eastern dye and lacquer tradition and set against the classic rows, Debt is an oxblood diamond, the Sun is a square tile of dawn, and the Shadow back is a night version of our own back.')
    para('Previews (2x unless said):')
    for s in [
        '`dominion-preview-risingsun.png`: your action phase with 3 Debt on the counter and your plate, Samurai still in play from last turn, Root Cellar just played, an Alley (Shadow) playable from your deck after the hand, the Shadow badge on the deck, two Events (Gather, Continue) and Good Harvest asleep with 3 of 8 Suns left.',
        '`dominion-preview-risingsun-awake.png`: your buy phase after Harsh Winter woke: you owe 2, so every pile and Event shows the owe mark and PAY DEBT is lit; Debt on the Silver and Tea House piles; the Prophecy zoomed in the landscape zoom spot.',
        '`dominion-preview-risingsun-eleven.png`: Rich\'s turn in a game of 11 kingdom piles (Approaching Army dealt Snake Witch), Riverboat\'s set aside Tea House on its pile, a Prophecy with no Events, Rich\'s deck topped by a Shadow back with 2 Shadow cards inside.',
        '`dominion-preview-risingsun-setup.png`: the setup screen with RISING SUN chosen, HEADING EAST lit, the ten cards, two Events and the Prophecy.',
        '`dominion-risingsun-screens.png` (1x): setup, Cards in Supply (Events and Prophecy tab, then the Kingdom tab), Kitsune choose two, Sickness, Kind Emperor in the status bar, the title with the seal, the end screen.',
        '`dominion-risingsun-effects.png`: key frames of the six new effects (14.9).',
        '`dominion-risingsun-pictures.png` (3x): the 54 pictures, zoom size above, table size below.',
        '`dominion-risingsun-frames.png`: every new frame bare and in use, the landscape cards at both sizes and in both Prophecy states, the Shadow back in all five rows and at zoom size, the deck badges, Debt on a pile, and the new sprites at 3x.',
        '`dominion-risingsun-colour-check.png` (half size): the three Rising Sun tables and the setup screen through deuteranopia, protanopia, tritanopia and grey.',
    ]:
        P_('- ' + s)
    P_('')

    # ---- 14.1
    P_('### 14.1 What I decided for you')
    P_('')
    for s in [
        '**Section 2.1 grows from 15 to 21 tone rows**: Duration, Shadow, Omen, Command, Event and Prophecy, added after Lit so the first 15 keep their order. The ABL parser (`tools/gen-dominion-art.py`) asserts 15 rows today: change it to 21. Section 2.2 gains one group, **Rising Sun** (Debt, Debt Rim, Debt Text, Sun Disc, Sun Spent), added at the end of 2.2 so the classic single colours keep their order (the picture tints and fixed extras that the parser lists after them move down by five). The picture palette stays at 24 colours.',
        '**Sprite headings grow from 124 to %d** (the parser asserts 124): the new frames, backs, pictures and sprites below all use the same `#### name (w x h, origin (x, y))` heading.' % (124 + count_new()),
        '**Landscape cards are 108 x 60 and 256 x 136**, not the suggested 108 x 56 and 176 x 128. At 176 wide the longest Prophecy rule (about 150 letters) needs 11 lines and the picture shrinks to 64 px; at 256 x 136 the 112 x 72 zoom picture is kept and 9 lines of 20 letters fit. 60 tall (not 56) gives the table card the same 10 px type band as a portrait card.',
        '**Precedence for multi type frames**: Duration, then Attack, Reaction, Shadow, Omen, Command, then the classic order (Curse, Victory, Treasure, Action). Duration wins because the card stays on the table and the frame must say so from across the screen. Every type still shows its icon in the band.',
        '**The three type line** (for example Action, Duration, Attack) does not fit the zoom band at 118 px: the band then drops ACTION (it is implied by every non Treasure kingdom card), so the line reads `DURATION-ATTACK` with three icons. The table band shows the frame type\'s icon first, the other icons after it, and the word only if it fits.',
        '**The owe state replaces the padlock** while you have Debt: the same place on the cost coin, a diamond with a bar across it, so "you cannot buy" always sits on the price.',
        '**A Prophecy that wakes is redrawn in the Omen row** (dawn rose), so asleep and awake differ by colour, by the icon (eye, then sun), by the word (ASLEEP, then the IN FORCE stamp) and by the rays.',
        '**The Prophecy and the Events live in the log panel**; the log keeps its two newest lines under them and opens in full with its arrow as before. A hovered Event or Prophecy zooms at (300, 236), over the in play panel.',
        '**Card names and rules**: the working names from the brief and `CardInfo` (with its short titles, IMP. ENVOY, RUSTIC VILL., MT. SHRINE, on table cards). The rules wording is placeholder text for layout, as before.',
        '**The kingdom presets** (HEADING EAST and the rest) come from the game data; the setup preview shows a sample ten, two Events and a Prophecy.',
    ]:
        P_('- ' + s)
    P_('')

    # ---- 14.2 palette
    P_('### 14.2 The new colours')
    P_('')
    para('The six rows are in section 2.1 (the last six rows), the single colours in section 2.2 (group Rising Sun). Here is what each is for and why it does not clash with the classic rows:')
    table(['Row', 'Base', 'Used for'], [[r, '`%s`' % TONE[r][2], TONE_NOTE[r]] for r in RS_ROWS])
    para('Gold is still coins only. Debt is the only oxblood diamond, and a Sun is the only rose tile. In grey, Command is the lightest frame of all, then Event (as light as Treasure, but landscape), Omen, Duration, and Shadow and Prophecy darkest; the shapes carry them where two are close (14.11). Command was first a darker bamboo; it turned into the Treasure gold in deuteranopia and in grey, so I lifted it to a light fresh green that no other frame comes near.')

    # ---- 14.3 types
    P_('### 14.3 Types: told apart without colour')
    P_('')
    table(['Type', 'Row', 'Corners', 'Band ends', 'Foot', 'Icon', 'Type word'],
          [[t, t, F.SHAPE[t][0], F.SHAPE[t][1], F.SHAPE[t][2], R.RS_TYPE_ICON[t], F.BAND_TEXT[t]] for t in F.RS_TYPES])
    for t in F.RS_TYPES:
        P_('- **%s**: %s.' % (t, F.SHAPE[t][3]))
    P_('')
    para('Corner styles new to this section: **step** (a 1 px stair of three pixels at table size, two 2 px steps at zoom) and **notch** (a square bite of 2 px, 3 px at zoom). Band ends: **clip** (a slant), **fade** (a 2 x 2 checker into the frame), **bead** (a single round bead), **step** (two steps). Feet: hourglass, cloud, rays, chevron, ticket (a perforation) and stars.')
    para('Multi type cards in the kingdom: Samurai (Action, Duration, Attack: Duration frame), Riverboat (Action, Duration), Ninja (Action, Attack, Shadow: Attack frame), Alley, Fishmonger, Ronin, Tanuki (Action, Shadow: Shadow frame), Kitsune (Action, Attack, Omen: Attack frame), the Omen cards (Action, Omen: Omen frame), Daimyo (Action, Command: Command frame).')

    # ---- 14.4 frames
    P_('### 14.4 Frames (tone grids)')
    P_('')
    para('Portrait frames use the geometry of 4.1 unchanged. The landscape geometry, from the card\'s top left:')
    lt, lz = F.LAND_TABLE, F.LAND_ZOOM
    table(['Part', 'Landscape table 108 x 60', 'Landscape zoom 256 x 136'], [
        ['Title plate', '(3, 3) 102 x 10; title 3 x 5 Ink, centred, row 6', '(5, 5) 246 x 18; cost badge at (7, 6) (Events only); title 3 x 5 at 2x, centred, row 9'],
        ['Picture window', '(4, 14) 48 x 28 (the table picture)', '(8, 26) 112 x 72 (the zoom picture)'],
        ['Side / rules', '(55, 14) 50 x 28 Paper: the cost badge at (57, 16) and the glance (Event); the sun pip and SUNS, ASLEEP or IN FORCE (Prophecy)', '(123, 25) 128 x 91 Paper: the rules, up to 9 lines of 20 letters, 5 x 7 Ink, centred, first row 29, pitch 9'],
        ['Strip', '(none)', '(8, 101) 112 x 15 Paper: Events BUY: USES 1 BUY; a Prophecy asleep its Sun tokens (9 x 9, 11 apart, 9 apart for 10); awake IN FORCE'],
        ['Type band', '(3, 46) 102 x 10; icon and word', '(5, 119) 246 x 12; icon and word in 5 x 7'],
        ['Foot', '(1, 57) 106 x 2', '(1, 132) 254 x 3'],
        ['Corner', '3', '6'],
    ])
    for t in ('Duration', 'Shadow', 'Omen', 'Command'):
        block('frame_%s_table (56 x 80)' % t.lower(), 'The %s frame, table size: %s.' % (t, F.SHAPE[t][3]), FR_LEGEND, F.card_frame(t, F.TABLE))
    for t in ('Duration', 'Shadow', 'Omen', 'Command'):
        block('frame_%s_zoom (128 x 176)' % t.lower(), 'The %s frame, zoom size.' % t, FR_LEGEND, F.card_frame(t, F.ZOOM))
    for t in ('Event', 'Prophecy'):
        block('frame_%s_land_table (108 x 60)' % t.lower(), 'The %s landscape frame, table size: %s. An awake Prophecy uses this grid in the Omen row.' % (t, F.SHAPE[t][3]) if t == 'Prophecy' else 'The %s landscape frame, table size: %s.' % (t, F.SHAPE[t][3]), FR_LEGEND, F.card_frame(t, F.LAND_TABLE))
        block('frame_%s_land_zoom (256 x 136)' % t.lower(), 'The %s landscape frame, zoom size (the strip plate is part of it).' % t, FR_LEGEND, F.card_frame(t, F.LAND_ZOOM))

    # ---- 14.5 shadow back
    P_('### 14.5 The Shadow back, and Shadow cards in a deck')
    P_('')
    para('A Shadow card\'s back is night where the plain back is day: the seat row\'s darkest tone, rows of waves, cloud bars and a crescent moon medallion in place of the sun. It is drawn in the same rows as the plain back (Back, Seat 1 to 4), so it still says whose card it is, and it is much darker in grey. It shows wherever a Shadow card is face down and known: on top of a deck after a Shadow card is put there, in a computer\'s hand when the rules reveal it, in the shuffle.')
    block('back_shadow_table (56 x 80)', '', '`12345` tones 1 to 5 of the Back row or a Seat row; `A` Ink', F.card_back_shadow(F.TABLE))
    block('back_shadow_zoom (128 x 176)', '', '`12345` tones 1 to 5 of the Back row or a Seat row; `A` Ink', F.card_back_shadow(F.ZOOM))
    para('**The deck shows when Shadow cards are inside it**: the Shadow badge, 20 x 13 (26 for two digits), its top left at the deck\'s (-2, 71), the mirror of the count badge: Ink, a Shadow 2 rim, a Shadow 5 plate, `icon_moon` at (3, 3), the count in 5 x 7 Paper at (12, 3). It counts the Shadow cards in your own deck (known to you) and, for a computer, only those the rules have shown.')
    para('**Shadow cards IN DECK**: when a Shadow card in your deck may be played, it is drawn after your hand, at the next hand slot plus 8 px, as a hand card (with all hand states) inside a dashed Shadow 2 frame 4 px round it (3 on, 3 off), with IN DECK in 3 x 5 Shadow 1 on a Mat gap in the frame\'s top edge, row %d.' % SR.IN_DECK_LABEL_Y)

    # ---- 14.6 pictures
    P_('### 14.6 The pictures')
    P_('')
    para('All 54 on the 24 colour picture palette (2.3), in the same woodcut style: Ink keylines on things, none on the sky, light from the top left, a dusk or dawn sky for the eastern scenes, upswept eaves, paper screens, red lanterns. The last four kingdom cards (Artisan, Harbinger, Merchant, Poacher) are in the classic medieval look.')
    table(['Card', 'Kind', 'The picture'], [[c[1], ', '.join(c[2]), PICS[c[0]]] for c in P.RISING])
    for k, title, types, cost, f in P.RISING:
        block('pic_%s_zoom (112 x 72)' % k.lower(), '', 'the picture palette (2.3)', P.draw(k, P.LARGE))
        block('pic_%s_table (48 x 28)' % k.lower(), '', 'the picture palette (2.3)', P.draw(k, P.SMALL))

    # ---- 14.7 sprites
    P_('### 14.7 Sprites')
    P_('')
    para('Kept in their own list (`ui_rs.RS`), so the classic sprite list and its order do not change. Type icons are Paper on Ink like the classic ones; on a dark ground (status bar, help text, the end screen) they sit on a 9 x 9 tile: Ink rim, Paper inside. **Debt is a diamond, never round and never gold**; the number on it is Debt Text. **A Sun is a 9 x 9 square tile**, drawn in the Omen row.')
    for s in R.RS.values():
        spr_block(s)

    # ---- 14.8 table
    P_('### 14.8 The table (final positions)')
    P_('')
    table(['Thing', 'Position and treatment'], [
        ['Rising Sun panel', 'the log panel %s; with a Prophecy and Events: the Prophecy strip, the two Events, then the two newest log lines at rows 351 and 361 (pitch 10); with Events only: Events at row 256 and the log under them; with a Prophecy only: the strip and the log' % (SR.RS_PANEL,)],
        ['Prophecy strip', '%s: Ink, the row\'s tone 3 with a tone 2 top and tone 4 bottom, a Paper plate 3 px in. Asleep (Prophecy row): `icon_eye` at (6, 5), the name 5 x 7 Ink at (16, 5), ASLEEP 3 x 5 Prophecy 4 right aligned, the Sun tokens from (6, 16) 11 px apart, `N OF M SUNS LEFT` 3 x 5 right aligned. Awake (Omen row): `icon_sun`, an IN FORCE stamp (Paper on Omen 4), the rule in 3 x 5, rays of Omen 1 and 2 every 8 px above the top edge' % (SR.PROPHECY_STRIP,)],
        ['Events', 'table size landscape cards at %s and %s (%s and %s without a Prophecy). States as a pile: affordable (Glow ring and dotted ring), hover (Hover ring), too dear (dimmed picture, padlock at (58, 17)), owe (dimmed picture, the owe mark at (58, 17)). One Event: the second slot holds a 3 x 5 Text Dim note on what an Event is' % (SR.EVENT_SLOTS[0], SR.EVENT_SLOTS[1], SR.EVENT_SLOTS_NO_PROPHECY[0], SR.EVENT_SLOTS_NO_PROPHECY[1])],
        ['Debt counter', 'on the status bar after the coins: a 1 px Panel 1 rule, `cnt_debt_1` (or `_2` for 400 ms after a change), the number 2x Text Warn, DEBT 1x Text Dim. Shown only while you owe'],
        ['PAY DEBT', 'button %s, left of the main button on the same row; disabled when you owe nothing or have no coins; hover and press as every button' % (SR.BTN_PAY,)],
        ['Nothing can be bought', 'while you owe, every pile and Event is in the owe state; the hint line says YOU OWE N: PAY YOUR DEBT BEFORE YOU BUY in Text Warn'],
        ['Plate Debt', '`debt_9` at the plate\'s (150, 23), the number 5 x 7 Text Warn at (161, 25)'],
        ['Debt on a pile', '`debt_13` at the card\'s (2, 12) (the picture\'s top left, clear of the count badge and the cost), the number 3 x 5 Debt Text at (7, 16)'],
        ['Riverboat\'s card', 'a 60 x 11 Paper slip across the Riverboat pile at (-2, 33): Ink keyline, Action 3 ends 3 px wide, the short title 3 x 5 Ink, centred, a 2 px Ink cord up to the boat'],
        ['Durations from an earlier turn', 'at the left of the in play panel, each with a 15 x 8 tab over its top edge (Ink, Duration 2, `icon_hourglass`), LAST TURN 3 x 5 Duration 2 under them, a dotted Duration 3 rule after them, then this turn\'s cards'],
        ['The 11th pile', 'a Prophecy that adds a pile: the Curse pile moves to %s and the new pile takes %s with PROPHECY 3 x 5 Prophecy 2 above it' % (SR.FIXED_11['Curse'], SR.FIXED_11['extra'])],
        ['Landscape zoom', 'a hovered Event or Prophecy zooms at %s with the usual checker shadow' % (SR.LAND_ZOOM_SPOT,)],
    ])

    # ---- 14.9 screens and effects
    P_('### 14.9 Screens, dialogs and effects')
    P_('')
    table(['Screen', 'What changes'], [
        ['Setup', 'in the KINGDOM panel: CLASSIC and RISING SUN chips at %s and %s (row 59), THE EASTERN CARDS 3 x 5 beside them; six kingdom chips 118 x 13 in two rows from (414, 76), 122 apart, 15 rows apart (%s); the ten table cards from %s, 72 apart, rows 84 apart; the Events and Prophecy as table landscape cards at %s. CARDS IN SUPPLY and SHUFFLE move to the bottom row at %s and %s, a one line note on the preset above them at row %d. With CLASSIC chosen the screen is the classic one' % ((414, 59), (506, 59), ', '.join(XR.RS_KINGDOMS), XR.SETUP_CARDS[:2], ', '.join(str(p) for p in XR.SETUP_LAND), XR.SETUP_BTN_SUPPLY[:2], XR.SETUP_BTN_SHUFFLE[:2], XR.SETUP_NOTE_Y + 6)],
        ['Cards in Supply', 'two tabs under the title at row 24: KINGDOM (the classic page) and EVENTS AND PROPHECY: the Events as landscape zoom cards at (128, 48) and (416, 48), the Prophecy at (272, 208) with its Sun tokens, each with a one line note in 3 x 5 Text Dim. The landscape zoom reads the whole rule (9 lines of 20 letters, about 150 letters)'],
        ['Kitsune', 'a 560 x 300 dialog: the zoom card, four 184 x 44 toggle tiles in a 2 x 2 grid with a tick box; chosen tiles are lit (Lit 3), the rest grey out once two are chosen; CHOSEN 2 OF 2 with the 3x number; DO THESE (primary) and CLEAR; keys 1 to 4'],
        ['Sickness', 'a 672 x 248 dialog at the start of your turn: the Prophecy zoom (awake) at the left; CHOOSE ONE 2x; over each choice what it costs (your deck with a Curse landing on it; three cards fanning out); two 180 x 56 buttons CURSE ON DECK and DISCARD 3; keys 1 and 2'],
        ['Kind Emperor', 'no dialog: the status bar asks (`icon_sun` on its tile, the hint in Omen 2), the Action piles are lit and the rest grey, the main button names the hovered pile (GAIN SAMURAI)'],
        ['Title', 'unchanged, plus the RISING SUN seal (32 x 32 at 2x) to the right of the ribbon when the last game or the chosen variant is Rising Sun: Omen 4, a Paper keyline 3 px in, `icon_sun` on its tile, RISING and SUN in 3 x 5 Paper'],
        ['End', 'the sub line adds THE SUN ROSE ON TURN N; the seal at 1x in the panel\'s top right; unpaid Debt shown under the name in Text Dim (`debt_9`, the number, UNPAID: it does not change the score); the Prophecy in force named above the buttons'],
    ])
    table(['Effect', 'Frames and timing'], [
        ['A Sun leaves', '4 frames, 60 ms each: the tile lifts 2 px a frame and fades into the Paper by a 2 x 2 dither (1, 2, 3 of 4 pixels), the spent tile shows, the count ticks on the last frame; the pip (`sun_pip`) flies to the taker\'s plate in 200 ms'],
        ['The Prophecy wakes', '6 frames: the rays grow over the strip (2 frames, 80 ms), the strip turns to the Omen row with IN FORCE, then a 328 x 34 banner (Omen 5 plate, Omen 4 rim, THE SUN HAS RISEN 5 x 7 Omen 1, the Prophecy\'s name and IN FORCE FOR EVERYONE 3 x 5 Paper) drops 16 px over the table centre in 150 ms, holds 1.5 s and rises away'],
        ['Debt lands', 'the diamond drops 12 px in 4 frames of 40 ms with a 1 px bounce, the number ticks up one a frame, the counter shows `cnt_debt_2` for 400 ms'],
        ['Debt is paid', 'a coin flies from the coin counter into the diamond per point (80 ms each), both numbers tick down, at 0 the diamond dims by a checker and goes'],
        ['A Shadow card leaps', 'the Shadow back rises out of the deck (3 frames, 40 ms), flips by a horizontal squash (3 frames), and lands face up in the IN DECK frame with the play dip; the badge counts down'],
        ['Divine Wind', 'a band of Prophecy 1 and 2 wind lines crosses the kingdom left to right in 8 frames (60 ms); each pile fades under it by dither; then the new piles deal in left to right, 40 ms apart'],
        ['An Event is bought', 'hover, press (1 px down), a 4 x 4 punch hole in the title plate\'s right end, a dotted Paper ghost outline rises 6 then 12 px and fades (2 frames, 80 ms), the buys counter ticks'],
    ])

    # ---- 14.10 checks
    P_('### 14.10 Checks')
    P_('')
    bad = check.validate_rs()
    for s in [
        'Sprite check for this section (run by the generator): every new sprite fits its size and its legend, every new frame and both Shadow backs have their exact size and only frame letters, all 108 picture blocks have their size and only picture palette letters: **%s**. No legend passes 16 colours.' % ('passed' if not bad else ', '.join(bad)),
        'The classic previews and sheets come out pixel for pixel as before. `tools/gen-dominion-art.py` reads this file with its two counts changed (21 rows, %d sprites) and writes the classes.' % (124 + count_new()),
        'Types differ by corners, band ends, foot and icon (14.3); Debt by shape (diamond) as well as colour; the Sun by shape (square tile); asleep and awake by icon, word and rays as well as colour; owing by the owe mark, not only by the dim.',
    ]:
        P_('- ' + s)
    P_('')
    table(['Text', 'On', 'Ratio'], [[a, b, '%.1f' % c] for a, b, c in check.contrasts_rs()])
    para('Paper on Duration 3 is low (2.9), so the Duration type word is Ink (4.6), as on the light classic bands.')

    # ---- 14.11 weakest
    P_('### 14.11 My three weakest points, and what I would do next')
    for s in [
        '**Shadow and Attack frames have the same lightness** (night river and the mauve grey of Attack): in grey and in deuteranopia they differ only by shape (notched corners, faded band ends and a cloud foot against the square corners and saw teeth of Attack) and the icon. Ninja is both, so it matters less there, but an Alley beside a Samurai would be the hardest pair on the table. Duration and Curse are the next closest. The palette is full at that lightness; next I would give the Shadow frame a pattern in its whole border (a 1 px dotted wave), not only in the foot.',
        '**The Rising Sun panel is crowded.** With a Prophecy and two Events the log is down to two lines, and the awake Prophecy\'s rule in the strip is cut to one line of 3 x 5 (the zoom has it in full). Next: try the Prophecy as a slim strip across the top of the supply mat instead, which would give the log its six lines back.',
        '**The landscape zoom covers most of the in play panel** while an Event or Prophecy is hovered. It is short and only on hover, but a player checking a Duration in play and an Event at once cannot see both. Next: hide the zoom as soon as the pointer leaves the card, or try a spot over the supply\'s lower row.',
    ]:
        P_('- ' + s)
    P_('')


def count_new():
    """Headings this section adds: 8 portrait frames, 4 landscape frames, 2 Shadow backs, 108 pictures, the sprites."""
    return 8 + 4 + 2 + 2 * len(P.RISING) + len(R.RS)
