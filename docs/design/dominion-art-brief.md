# Dominion: art and screen design brief

Written for: a designer (Claude Desktop) who will produce the look of the game. It is a brief, not a spec: the numbers under "The hard limits" are fixed, the rest is a starting point and you should push back where you have a better idea.

## What this is

ProGriddle is a framework for grid based games written in OpenEdge ABL. We have built Life, Minesweeper, Battleships, Tetris, 2048, Snake, Space Invaders, Asteroids, Centipede, Xevious, Rogue, Cuber, Blast Buddies, FOR EACH, Draughts and Football Manager. The next game is a **deck building card game for 2 to 4 players**: one human at the bottom of the screen and one to three computer players. Everyone starts with the same small deck of weak cards, and on each turn you play one action card, spend your coins to buy a card from the shared supply of piles in the middle of the table, then discard everything and draw five new cards. Your deck gets stronger (and slower) as you buy. The game ends when the big victory pile or three piles are empty and whoever owns the most victory points wins.

**Working title: Dominion**, with the published game's card names kept for now (the owner will rename before any publishing). **The artwork is a different matter: it must be entirely original.** Do not copy, trace or echo the published game's card illustrations, frames, box, logo, typeface or colour scheme. Design your own look and your own small pictures for the same roles. A medieval theme is the obvious one, so please push it somewhere of your own (a storybook, a map table, a guild hall, a night market, woodblock prints, stained glass) and hold that one idea.

The tone is **warm, clear, a little humour**. People will play long sessions, so it must be easy on the eye and above all **easy to read at a glance**.

### The quality bar (please read twice)

**This must feel like a professional, shipped game, as good as the pixel canvas allows.** Not a prototype and not a tech demo. When in doubt, spend the effort on polish rather than on more content. Concretely:

- **One coherent visual system.** One light direction (say top left) for every card, button and panel, one outline rule, one shadow rule, one corner style, and one set of spacing units (for example everything sits on an 4 pixel grid, with 4, 8 and 16 as the only gaps). State the system in a short style guide at the top of your file, then follow it everywhere.
- **A clear visual hierarchy.** On the main screen the eye must go first to your hand and the coin count, then to the supply, then to the opponents, then to the log. Size, contrast and brightness do that, not decoration.
- **Every interactive thing has all its states drawn**: normal, hover, pressed, selected, disabled, and (for cards) playable, not playable, affordable and too expensive. No state may be left to the code to fake.
- **Every action has visible feedback.** A click that does nothing looks broken. Give the player a "cannot" response (a small shake of the card, a dim flash and a one line reason in a hint bar) as well as the success responses.
- **Typography and alignment are pixel perfect.** Text on a consistent baseline, numbers right aligned in columns, no text touching a border, nothing half a pixel off in your own mind. Choose where the 5 x 7 font is used at 1x, 2x and 3x and keep to that scale of sizes (for example 1x for rules text and logs, 2x for headings and counters, 3x only for the title).
- **Craft in the pictures.** Each card picture has a clear silhouette, a restrained palette, a consistent outline and shading style, and a readable focal point at 48 x 28. Use selective outlines, hand placed dithering only where it helps, and a highlight pixel where light would catch. Avoid noise.
- **Motion has weight.** For each effect give the frames, the timing in milliseconds and the easing in a word (snap, ease out, overshoot), so cards slide and land with anticipation, settle and a small shadow change, never just teleport.
- **The first five seconds and the last five.** A title screen and a setup flow that feel like a finished product, and an end screen that gives a moment of reward.
- **Room to grow the canvas.** If 640 x 400 is too tight for the quality you want (the 4 player table with a 10 card hand is the test), say so and propose another size (up to **960 x 600**), with the reason, and we will make the canvas that size. Quality matters more than keeping the size.
- **Show your own critique.** Before you hand it back, list the three weakest things in the design and what you would do next to fix them.

## How the picture is made (please read, it decides what is possible)

The game draws on a **pixel canvas** (the same one Space Invaders, Centipede, Xevious, Cuber and Football Manager use): a grid of pixels, each pixel one flat 24 bit colour, shown scaled up with hard nearest neighbour edges. Sprites are drawn over a background that is already coloured. This game is mostly **a table of cards and text**, so the card design and the pixel text carry the look.

### The hard limits

- The canvas is **640 columns by 400 rows**, shown at 2x (1280 x 800) where the screen is big enough, else at 1x. A different size is allowed if you ask for it and say why. **Every detail must still read at 1x.**
- **No anti-aliasing and no blending.** A pixel is one colour and a later draw replaces an earlier one. Transparency is a pixel you leave out. A soft shadow or glow is made of extra pixels in dimmer colours.
- **Cards come in two sizes that the game draws from one design:**
  - **Table card: 56 wide by 80 high.** Used for the hand, the cards played, and the supply piles. It shows the **frame, the cost badge, the title, a small picture and the type band only**. There is no room for the rules text.
  - **Zoom card: 128 wide by 176 high.** Shown when the player hovers over or right clicks any card, and in the choice dialog. It has the full **title, picture, rules text, type band, cost badge and (for victory and curse cards) the points**. If you want the zoom card to be a 2x enlargement of the table card's frame, say so.
  - **The picture area** inside the frame is **48 x 28** on the table card and **112 x 72** on the zoom card. Draw **both sizes for every card** (the small one is not a shrunk copy of the large one, a 48 x 28 picture needs its own simple shapes). If that is too much work for the 17 later cards, say which you would give only in the large size and have us shrink them (we would sample, so tell us what to avoid).
- **Text is made of pixels too.** We have a **5 x 7 capital letter font** (digits and basic punctuation), drawn at 1x, 2x or 3x, in one colour or a vertical gradient, with an optional one pixel dark outline. **Lower case is not available.** On a 56 pixel card a 5 x 7 title fits about **8 letters** (6 pixels a letter), so **a 3 x 5 font** (capitals and digits, 4 pixels a letter, about 12 letters) for the table cards would be very welcome, give its glyph bitmaps. The zoom card's rules text is 5 x 7 at 1x (about 20 letters a line, up to 6 lines): we write the lines, you give the area. If you want a lower case font for the rules text (4 x 6, or 5 x 7 with descenders), give it too.
- **Cheap per frame.** A table is at most 4 players' areas, about 30 cards on view and up to **40 particles** (single pixels or lines of 2 or 3). Screens that are only cards and panels cost nothing. A full screen effect that changes every pixel every frame is not affordable. Cards are drawn once into sprites and reused.
- **Colours must be told apart by more than hue** (see `docs/accessibility.md`): **card types** (treasure, victory, action, attack, reaction, curse) must differ by **frame shape or a type icon as well as colour**; **playable, not playable, affordable and too expensive** must differ by a mark (a badge, a dimmed picture, a padlock) and not only by colour; and **your turn and the others' turns** must differ by more than a colour change.

### The sprite format we will use

A sprite is rows of characters, one per pixel, with a legend. `.` is transparent. Give frames as separate blocks, for example `Card frame action table`.

Use the **tone format** of the Snake and Tetris art: for a part that is recoloured or shaded (a frame in a type colour), the rows use `1` (highlight), `2` (light), `3` (base), `4` (shade), `5` (edge), and a colour table gives the five hex values for tones 1 to 5 for each colour row (treasure, victory, action, attack, reaction, curse, the card back, each player's colour). Anything with its own fixed colour uses letters `A` to `H` with their own hex values in the legend. Keep each sprite's legend to **16 colours or fewer**, and say so if you need more. Look at `docs/design/snake-art.md` section 0 for how that file lays it out: we paste the result into code with no decisions left. The 31 card pictures may share one **picture palette** (say so, with up to 24 colours) so the table does not look patchy.

## The game, so the screens make sense

- **The table.** The supply is **17 piles** in the middle: the **7 fixed piles** (the three coins Copper, Silver and Gold, the three points cards Estate, Duchy and Province, and the Curse) and **10 kingdom piles**, picked at random at the start. Each pile shows its top card, a **count** of cards left, and the **cost**. A pile that is empty must be obviously empty.
- **The player's areas.** Each player has a **deck** (a face down pile with a count), a **discard pile** (face up, top card, count), a **hand** (human: face up; computers: face down, a count only), and a **play area** for the cards played this turn. **Only one player's area is shown at a time** (see "The layout model" below): the **viewed player**, the human by default, whose deck, discard, hand and play area fill the lower part of the screen. The others are rows in a **player list** at the side with their name, a portrait, their score and a count of their hand, and **clicking a row shows that player's area** (their discard, their played cards, their deck count) at the top or in the main area. A computer's hand is always face down, a count only.

### The layout model (from a reference we like)

We looked at how an online version handles 4 players and want the same idea, **drawn in our own style**. This is a **layout and flow reference only: do not take any of its look** (its painted backgrounds, card art, frames, fonts or colours). What we like:

- **A player list in a column on one side**: one plate per player with the name, the score and the turn marker. The current player's plate is lit. Clicking a plate switches the viewed player. It scales from 2 to 4 players with no extra layout work.
- **The supply on the left and in the middle**: the **7 fixed piles in two narrow columns** on the left (coins and points in pairs, the Curse alone at the bottom), and the **10 kingdom piles in a 5 by 2 grid** in the middle. Every pile shows its **count in a corner badge** and its **cost in a coin badge**, and the cards are big enough to read the title and picture.
- **A status bar between the supply and the hand** that reads like a sentence: **"1 ACTION | 1 BUY | (coin) 0"** and under it a **hint line** that says what the player may do now ("YOU MAY BUY CARDS", "CHOOSE A CARD TO TRASH"). The main button sits at its right end and **changes its label with the phase** (END ACTIONS, END BUYS) and a second button, **AUTOPLAY TREASURES**, sits above it.
- **The trash** as a small labelled pile with a count in a top corner, clickable to view.
- **The hand along the bottom**, the deck and discard piles beside it with counts, and the played cards in a row above the hand.
- **A pile that is out is greyed with a 0**, a card that cannot be chosen is dimmed.
- **The table shows mostly pictures; the details live on their own screen.** The online version keeps the table clean (title, picture, cost, count) and has a **CARDS IN SUPPLY button** that opens a separate screen with the 10 kingdom cards at full size in a **5 by 2 grid**, each with its full rules text, type line and cost, then a way back. We want the same: **the table card carries no rules text**, a **DETAILS button** opens the supply details screen, and hovering or right clicking any card anywhere still shows its zoom card. The details screen must be **calm and very readable**: it is where a player learns the kingdom before the first turn, so it should also open from the setup screen. The 5 by 2 grid of zoom cards must fit the canvas with room for a heading and a back button, which is one more reason to propose a larger canvas or to size the zoom card to fit (say which).

Please improve on it where you can: it feels crowded and the supply cards are small, the text is hard to read on a busy picture, and nothing explains what each counter means. Aim for **calmer, cleaner and more legible**, which is the quality bar below.
- **The trash**: one shared pile where trashed cards go, viewable on request.
- **The turn** has three phases, shown in a small **phase tracker**: **ACTION, BUY, CLEANUP**. A counter shows **actions** (you start with 1), **buys** (you start with 1) and **coins** (0). Any of the three can go up during the turn. The human clicks a card in hand to play it, then supply piles to buy, then End Turn. The game also **auto plays treasure** with one button (PLAY ALL TREASURE).
- **Choices.** Some cards pause the game and ask the player a question, so the screen needs three **dialogs** (see section 4): **pick cards from your hand** (for example discard any number, or trash up to 4), **pick a card from the supply** (gain a card costing up to a number), and **pick one of two or more options**. Another player's attack can ask the human **to react** (reveal a reaction card or not), and an attack makes the human discard down to 3 cards.
- **The computer players** take their turns one step at a time, with a short pause for each, so the human can follow. A **log** panel keeps the last 8 lines ("RICH PLAYS SMITHY, DRAWS 3", "RICH BUYS SILVER"). The player being waited on is always marked.
- **The end.** A screen with every player's cards by type, the victory points and the winner, and a play again hint. A tie is shared.

### The cards (31 pictures, plus frames)

Each card has a **title**, a **cost** (0 to 8 coins), one or more **types**, and a rules line. The pictures are small and funny or handsome, **one clear object or figure each** that can be read at 48 x 28. Short wording is given only so you can see what the card is about (we write the final text).

**Required now (17):**

| Card | Types | Cost | What it does (for the picture) |
|---|---|---|---|
| Copper | Treasure | 0 | 1 coin |
| Silver | Treasure | 3 | 2 coins |
| Gold | Treasure | 6 | 3 coins |
| Estate | Victory | 2 | 1 point |
| Duchy | Victory | 5 | 3 points |
| Province | Victory | 8 | 6 points |
| Curse | Curse | 0 | minus 1 point |
| Cellar | Action | 2 | discard cards, draw as many |
| Moat | Action, Reaction | 2 | draw 2; protects from an attack |
| Village | Action | 3 | draw 1, 2 more actions |
| Woodcutter | Action | 3 | 1 more buy, 2 coins |
| Workshop | Action | 3 | gain a card costing up to 4 |
| Smithy | Action | 4 | draw 3 |
| Militia | Action, Attack | 4 | 2 coins, others discard to 3 cards |
| Remodel | Action | 4 | trash a card, gain one costing up to 2 more |
| Market | Action | 5 | draw 1, 1 action, 1 buy, 1 coin |
| Council Room | Action | 5 | draw 4, 1 buy, others draw 1 |

**Wanted soon (14, same frame and size rules, can follow in a second pass):** Gardens (victory, scores for deck size), Feast, Throne Room, Witch (attack, gives curses), Library, Bureaucrat (attack), Thief (attack), Spy (attack), Mine, Moneylender, Festival, Laboratory, Chapel, Adventurer.

Each card also needs a **type line** shown on the frame (for example TREASURE, VICTORY, ACTION, ACTION - ATTACK, ACTION - REACTION, CURSE) and **a type icon** that works without colour: please design **one small 7 x 7 icon per type** (coin, banner, scroll, sword, shield, skull) and say where it sits on each card.

## What we need from you

### 1. Art direction and palette
A name and a one paragraph idea for the look, and a **palette** as a table of names and hex values: the table (background, a surface texture or pattern), panels and borders, the text (normal, dim, highlighted, warning), the six **type colours** (with their five tones), the card back (and a back for each of the four players, so a pile of someone's discard shows whose it is), the coin and victory point colours, the pile count badge, the playable highlight, the unaffordable shade, the phase tracker states and the log.

It should be a **sibling of the other games, but its own thing**. The nearest ones are Lantern Glass (Tetris and Snake: dark navy, one amber lamp, glassy jewel colours), Space Invaders (neon pink, violet and cyan), Moonlit Bed (Centipede), Skylark (Xevious), Dusk Lamps (Cuber), the Football Manager "Chalk and Floodlights" and the ASCII look of Rogue. Please do not reuse those palettes. Say which colours are the same on purpose across things (for example "everything that is a coin is the same gold").

### 2. The table and card frames
- **The table backdrop**: the whole 640 x 400 play surface, drawn once. Rich but darker and less saturated than the cards so the cards stand out. Include a clear **supply zone** (the middle), a **player zone** for you (the bottom) and **the player list column** (room for 4 plates, the same layout for 2, 3 and 4 players, with unused plates absent). Say where the viewed player's area goes when it is an opponent (their played cards and discard shown in the same place as yours, clearly marked as theirs, with the human's hand tucked away or dimmed).
- **Card frames** for the six types in both sizes, the **card back**, an **empty pile slot** (an outline that shows there was a pile), a **selected** and a **playable** treatment, and a **greyed out** treatment for a card that cannot be chosen.
- **Pile decoration**: the stack look (a pile of 1 card, 2 to 5, many) so the height of a pile reads at a glance, and a **count badge** (up to 2 digits) and a **cost badge** (a coin with a digit 0 to 8).
- **The panel style**: a border, a title bar, a row highlight, a button (normal, hover, pressed, disabled), a small scroll arrow, and a modal dialog frame with a dim backdrop (a 50 percent checkerboard of the table colour, since there is no blending).

### 3. Sprites (frame lists, with the sizes above)

| Sprite | Size | Frames and notes |
|---|---|---|
| Card pictures | 48 x 28 and 112 x 72 | 31 cards, one frame each |
| Card frame, table | 56 x 80 | 6 types, back, empty, selected |
| Card frame, zoom | 128 x 176 | 6 types, back |
| Type icons | 7 x 7 | coin, banner, scroll, sword, shield, skull |
| Coin | 8 x 8 | the cost and the coin counter, 2 frames (a glint) |
| Action, buy and coin counters | 12 x 12 | three icons for the counters, each with a "just changed" frame |
| Victory point icon | 8 x 8 | |
| Deck, discard and hand icons | 12 x 12 | for the count labels |
| Portraits | 24 x 24 | 4 players (a human and three computers, each with a face and a **different personality** that matches the computer's level: cautious, greedy, scheming), and a small "thinking" frame |
| Player plate | about 96 x 24 | normal, current turn, viewed, waiting for an answer; room for a name of 12 letters, a score and a hand count |
| Status bar and hint bar | any | the "ACTIONS, BUYS, COINS" bar with a hint line underneath, and the phase button in its 4 states |
| Turn marker | 12 x 12 | an arrow or a lamp that shows whose turn it is, 2 frames |
| Phase tracker | any | ACTION, BUY, CLEANUP, each lit and unlit |
| Trash can | 24 x 24 | the trash pile, empty and with cards |
| Cursor | 12 x 12 | a pointing hand, a "cannot" version, 2 frames |
| Crown or laurel | 24 x 24 | the winner |
| Buttons | any | END TURN, PLAY ALL TREASURE, OK, CANCEL, in 4 states |

Two points: **every frame must fit its size** (or you say how much it overhangs), and the frame lists above are a **minimum**. If you need an extra frame, add it and say where it would be used.

### 4. Screen layouts on the canvas
Give each screen as a list of "this text or sprite, in this colour, at this x and y" (origin at the top left), with the **font and its scale**:

- **Title / attract screen**: the name, a hint line (the controls), a blinking PRESS SPACE or CLICK TO PLAY, and a short animation (cards dealt or shuffled, a few frames, say how many pixels change).
- **Setup screen**: the number of opponents (1 to 3), each opponent's **level** (EASY, MEDIUM, HARD) and **name**, the **kingdom choice** (RANDOM, or one of a few presets), a start button. A **kingdom preview** shows the 10 chosen cards as table cards.
- **The table, the human's turn** (the main screen): the supply grid (17 piles in the layout you choose, say how they are arranged and the pixel positions), the human's hand in a row (up to 10 cards, **overlapping when more than 7**, say how much), the play area, deck and discard, the counters (actions, buys, coins), the phase tracker, the buttons, the player list, the status bar and its hint line, the log, and the **zoom card** panel. It must read at 1x. Also show it with **an opponent as the viewed player**.
- **The table, a computer's turn**: the same screen, with the opponent being waited on lit up, their played cards in a clear area, the log scrolling, and the human's cards dimmed and not clickable.
- **Pick from hand** dialog (the hand, selected cards raised, a count of "pick 0 to 4", OK, plus the card that asked), **pick from supply** dialog (the affordable piles lit, the rest greyed), **choose an option** dialog (2 or 3 big buttons with a label), **react** prompt (the attack, the reaction card, REVEAL and NO), **discard down to 3** prompt.
- **The supply details screen** (CARDS IN SUPPLY): a heading, the 10 kingdom cards as zoom cards in a 5 by 2 grid (give the pixel positions), a small row for the 7 fixed cards or a button to see them, and a BACK button. Include the **cost badge, the type line and the rules text** laid out on the zoom card, and show how a long rules text (up to 6 lines) and a two type card (ACTION - ATTACK) fit.
- **The pile viewer**: a scroll of the trash or a discard pile as table cards in a grid, with a close button.
- **The end screen**: each player's portrait, final points with a breakdown (estates, duchies, provinces, curses and the rest), the winner highlighted and a PLAY AGAIN button.
- **The paused and help screens**: the controls, and a one screen guide to a turn (ACTION, BUY, CLEANUP).
- Anything that makes the first five seconds feel special.

### 5. Effects (tell us which are worth it)
Ideas we think are affordable: a card **sliding** from the hand to the play area (the game moves the sprite, so give us only any trail or shadow), a **shuffle** shown as the discard pile riffling into the deck, a **draw** where the top card of the deck turns face up in the hand, a **glow or shimmer** on playable cards, a **coin counter that rolls** as it changes, a **purchase flourish** (sparkle on the pile as the card goes to the discard), a **pile running out** (a flash, then the empty slot), a **curse** arriving with a small puff, a **trash** (a card crumbling into particles of 2 to 3 pixels), a **new turn banner** that swipes across, and a **winner burst** of confetti. Say which you want, which you would drop and what you would add. Please keep an **animation speed** in mind: the game can slow or speed every move, so effects should be **a handful of frames each**, not long sequences.

## Later screens, so your style can cover them

Only the first screens need finished art now, but **please show one sketch or a short list for each of these** so the look holds together:

- **Duration and extra card types** (a card that stays out for another turn, a card that is split into two piles, a card that lives outside the supply): a frame variation or an extra band for each.
- **A game with 10 or more kingdom piles of a given set**: how the supply looks with 11 or 12 piles if a rule adds more.
- **The in game history** (optional): a scrolling log of the whole game.
- **Achievements or statistics** (optional): a page with win counts per opponent.

## Before you hand it back (checks)

- Every screen reads at 1x, and the card titles, the costs and the counters stay readable.
- The six card types, playable and not playable, affordable and not affordable, and your turn and the others' are told apart by shape, an icon or a mark as well as colour (run a colour blindness simulator over your preview).
- A pile's **count** and **cost** can be read without hovering, and an **empty pile** is obvious.
- Every card, icon and portrait fits its size, and the origin (usually the top left corner of the card) is stated for each.
- The hand stays usable at 10 cards and with 4 players.
- Nothing needs a full screen change every frame.
- Every colour is in the palette table, and every pixel of every sprite is either `.` or in a legend.
- Text has good contrast on every background it sits on.
- The pictures and frames are **your own**: nothing copied from the published game.

## How to give it back

One markdown file, **`docs/design/dominion-art.md`**, starting with the art direction and the palette, then: the panel styles and the table backdrop as fenced blocks (named, with sizes and legends), every sprite as a fenced block (named, with its size, its origin, its legend and the colour table for tone maps), the 3 x 5 (and any lower case) font glyphs, the animation recipes (frames, timings in milliseconds, how many pixels move), each screen as a list of "this text or sprite, in this colour, at this x and y" with the final positions of the supply grid, the hand and the strips, and the effects list with a one line recipe each. Aim for something we can paste into code with no further decisions.

Also give **preview images** drawn at 2x with nearest neighbour scaling: `docs/design/dominion-preview.png` (the table part way through a human turn, with a zoom card shown), `dominion-preview-choice.png` (a pick from hand dialog over the table), `dominion-preview-opponent.png` (a computer's turn), `dominion-preview-details.png` (the supply details screen) and, if you can, the title (`dominion-preview-title.png`) and the end screen (`dominion-preview-end.png`). If you want to try a variant, give two and say which you prefer. Say if anything in your design needs a rule of the game to change.

## Context

- **The rules and the code**: nothing exists yet; the plan is in `docs/design/dominion-plan.md`. The game follows the published rules, so design for **2 to 4 players**, up to **10 cards in a hand** (and rarely more, so say what happens at 12), piles of **up to 60 cards** (Copper) and decks of **up to about 60 cards**, scores that can be **negative**, and the 17 piles above. The game is **turn based** with short paced animations for the computer players, and everything is drawn from the game's state each time.
- **The nearest house style.** The Cookoff window (the launcher) is dark navy `0A0E16` with an orange accent. The other games' art is in `docs/design/` (`tetris-art.md`, `snake-art.md`, `space-invaders-art.md`, `asteroids-art.md`, `moonpatch-art.md`, `skylark-art.md`, `cuber-art.md`, `footballmanager-art.md`, with previews beside them). Look at `snake-art.md` for how a finished file looks and what level of detail is the right one, and `footballmanager-art.md` for dense screens of text and tables.
- **Sound** is built separately, in the same spirit as the others (chiptune style), so you do not need to design for sound.
