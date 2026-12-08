# Dominion, Rising Sun: art and screen design brief

Written for: the designer (Claude Desktop) who designed Dominion's "Woodcut and Walnut" look. This adds to that design. Everything in `docs/design/dominion-art.md` still holds (the 800 x 480 canvas, the style guide, the tone format, the picture palette, the fonts, no blending, types told apart without colour) unless this brief says otherwise.

## What is being added

The game is gaining an expansion as a second variant, chosen on the setup screen. It has an eastern, island theme: emperors, shrines, rice, riverboats, tea houses, spirit foxes. It brings new card types and new things on the table. The current game must look and play exactly as it does now.

**The art must be entirely original**, as before. Do not copy, trace or echo the published expansion's illustrations, frames, symbols or colours. In particular, do not reuse its token shapes and colours: design your own Debt and Sun marks. It should read as the same hand and the same workshop as the rest of our game: woodcut prints suit this theme very well, so lean into that, and keep the walnut table.

## 1. Pictures (54 new)

Every one is drawn at both existing sizes, **48 x 28 and 112 x 72**, with one clear focal point. The lines below say what each card does, only to suggest a picture.

### 1.1 Kingdom cards (29)

| Card | Types | Cost | For the picture |
|---|---|---|---|
| Alley | Action, Shadow | 4 | draw and discard; a narrow back street |
| Aristocrat | Action | 3 | a different bonus for each one you have out; a courtly figure |
| Artist | Action | 8 Debt | draws for variety; a painter at work |
| Change | Action | 4 | swap a card for a dearer one, on credit |
| Craftsman | Action | 3 | gain a card now, owe for it |
| Daimyo | Action, Command | 6 Debt | your next action happens twice; a lord |
| Fishmonger | Action, Shadow | 2 | one more buy, one coin |
| Gold Mine | Action | 5 | may take a Gold and owe 4 |
| Imperial Envoy | Action | 5 | draw 5, owe 2 |
| Kitsune | Action, Attack, Omen | 5 | a fox spirit, two tricks of four |
| Litter | Action | 5 | a carried chair; draw 2, two actions, owe 1 |
| Mountain Shrine | Action, Omen | 5 Debt | trash a card, then draw |
| Ninja | Action, Attack, Shadow | 4 | others discard down to 3 |
| Poet | Action, Omen | 4 | a verse; may draw a cheap card |
| Rice | Treasure | 7 | worth more the more kinds of card are out |
| Rice Broker | Action | 5 | trade a card for cards |
| River Shrine | Action, Omen | 4 | trash up to 2, may gain one later |
| Riverboat | Action, Duration | 3 | next turn it plays a card set aside |
| Ronin | Action, Shadow | 5 | a masterless swordsman; draw up to 7 |
| Root Cellar | Action | 3 | draw 3, owe 3 |
| Rustic Village | Action, Omen | 4 | two actions; trade 2 cards for 1 |
| Samurai | Action, Duration, Attack | 6 | others discard once; pays a coin every turn after |
| Snake Witch | Action, Attack | 2 | may return to her pile to curse the others |
| Tanuki | Action, Shadow | 5 | a trickster raccoon dog; trade up a card |
| Tea House | Action, Omen | 5 | draw, act, 2 coins |
| Artisan | Action | 6 | gain a card to hand, put one back on the deck |
| Harbinger | Action | 3 | draw; fetch a card from the discards |
| Merchant | Action | 3 | draw; your first Silver pays more |
| Poacher | Action | 4 | draw and a coin; discard if piles are empty |

The last four are base game cards in the old medieval theme, not eastern.

### 1.2 Events (10): things you buy but never own

| Event | Cost | For the picture |
|---|---|---|
| Amass | 2 | gain an action when you have none out |
| Asceticism | 2 | pay to thin your deck |
| Continue | 8 Debt | go back and act again |
| Credit | 2 | take now, owe for it |
| Foresight | 2 | find an action for next turn |
| Gather | 7 | three cards at once |
| Kintsugi | 3 | a bowl mended with gold |
| Practice | 3 | play an action twice |
| Receive Tribute | 5 | gifts after a busy turn |
| Sea Trade | 4 | ships; draw and trash |

### 1.3 Prophecies (15): a rule that wakes when the Sun tokens run out

Approaching Army (a fleet or host nearing), Biding Time (waiting, a hand held back), Bureaucracy (forms and seals), Divine Wind (a typhoon), Enlightenment (still meditation), Flourishing Trade (a full market), Good Harvest (sheaves, terraces), Great Leader (a banner and a figure), Growth (young fields), Harsh Winter (snow on a gate), Kind Emperor (an open hand, a gift), Panic (a crowd in flight), Progress (scaffolding, a rising tower), Rapid Expansion (new roofs going up), Sickness (a sick room).

## 2. Frames and types

- **New types**, each told apart by shape and a 7 x 7 icon as well as colour: **Duration** (your section 11.1 sketch is a good start: hourglass), **Shadow**, **Omen** (a sun mark), **Command**, **Event**, **Prophecy**. Say which wins the frame when a card has several (for example Action - Duration - Attack, Action - Attack - Shadow, Action - Attack - Omen), and how the zoom card shows a three type line in 118 px.
- **Landscape cards** for Events and Prophecies, in two sizes: a **table size** and a **zoom size**. Suggested: **108 x 56** and **176 x 128**, with the same picture sizes as other cards (48 x 28 and 112 x 72). Change them if something else reads better.
- **Shadow card back**: a back that is clearly different from the normal one, in all four seat rows. The deck stack should show when Shadow cards are inside it.
- **Cost badges**: a **Debt** badge in both badge sizes (digits 0 to 8), distinct in shape from the coin. Some cards cost Debt and no coins.

## 3. New things on the table

Propose positions on the 800 x 480 canvas. Our suggestions are below; change them if you have better.

- **The Prophecy and up to 2 Events.** Suggested: in Rising Sun games they take the log panel at (568, 252) 224 x 120: the Prophecy across the top with its **Sun tokens** (5, 8 or 10 for 2, 3 or 4 players), the two Events side by side under it, and two log lines at the bottom with the existing arrow to open the full log. Draw it with 0, 1 and 2 Events, with and without a Prophecy, and with the Prophecy **sleeping** and **awake** (it must be obvious that its rule is now on).
- **Debt**: a Debt counter beside actions, buys and coins in the status bar, a Debt count on each player plate, and a **PAY DEBT** button (the status bar already has AUTOPLAY TREASURES and the main button at its right end). Show that no card can be bought while you owe.
- **Debt on a supply pile** (one Prophecy puts it there): a mark on the pile that does not hide its count or cost.
- **Shadow cards waiting in your deck**: they can be played from there. Suggested: shown after the hand in a dashed frame marked IN DECK, playable or not like any hand card.
- **Duration cards** still working from an earlier turn, in the IN PLAY panel, told apart from this turn's cards.
- **An 11th kingdom pile** (one Prophecy adds one). Suggested: move the Curse to (8, 292) and put the extra pile at (72, 292).
- **A set aside card** that Riverboat plays: show which card it is, near the Riverboat pile or wherever reads best.
- **Setup screen**: a choice between the **current game** and **Rising Sun**; for Rising Sun the kingdom choices HEADING EAST, DAWN OF AN ERA, SPRING FORWARD, MONEY TO BURN, RANDOM and RANDOM MIXED (Rising Sun and current cards together), and a preview that includes the Events and Prophecy.
- **Cards in supply screen**: where the Events and the Prophecy are read in full. Prophecy and Event rules run to about 150 letters, so check the longest ones fit.
- **Title and end screens**: a small touch that says which variant is being played is enough.

### What is already on screen

Debt, Shadow cards, Omens and seven Prophecies are playable with stand-in art that we drew only to make them work. Treat it as a starting point to replace, not a design to keep:

- every new card has the same stand-in picture, and Shadow and Omen cards borrow the Action frame with a scroll icon;
- Debt is a plain red badge, and PAY DEBT is a button at (552, 223) 104 x 17;
- the Prophecy shares the log panel: its title in the panel heading, three lines of rules, small square Sun tokens, then four log lines (with Events it will need more of that space);
- the 11th pile is at (72, 292), with the Curse moved to (8, 292).

Three questions on screen also need a design:

- **Choose two of four** (Kitsune): a panel with four option buttons, the chosen ones lit, and a CONFIRM button.
- **A question asked by a Prophecy** (Sickness: take a Curse or discard 3): there is no card to show beside it, so it shows the Prophecy's own words in a box.
- **Gain any Action** (Kind Emperor): the status bar asks, with no price.

## 4. Effects

As before, a handful of frames each, no full screen change every frame: a Sun token leaving, a Prophecy waking (the big moment of a game, give it a banner), Debt landing on you and being paid off, a Shadow card leaping out of the deck, the supply being swept away and dealt anew (Divine Wind), an Event being bought. Sounds are made separately: no need to design them.

## How to give it back

Work in the existing generator, `docs/design/dominion-generator/`:

- Put the new pictures in a new module (for example `pictures_rising_sun.py`), as `pictures_later.py` does, and add the new frames, sprites, colours and screen positions to the existing modules and to the text of `doc.py`.
- Run `python run_all.py`, which rewrites `docs/design/dominion-art.md` and the preview PNGs. Our code is generated from that file, so keep its section structure and headings. New tone rows may be added to section 2.1 (tell us which, our script counts them), and no legend may pass 16 colours.
- Add preview images: `dominion-preview-risingsun.png` (a turn in progress with Debt, a Shadow card in the deck, two Events and a sleeping Prophecy), one with the Prophecy awake, an 11 pile table, the setup screen, and a sheet of the new pictures and frames.
- End with the three weakest points of the design, as before.

The pictures can come first if that helps: we can use them as soon as they arrive, with placeholders for the rest.
