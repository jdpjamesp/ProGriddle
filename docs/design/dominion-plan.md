# Dominion: build plan

A port of the deck building card game, for 2 to 4 players, one human and the rest computer players. The names are the original's for now (the owner will rename before any publishing). Rules come from the published rulebook as understood, written into `docs/design/dominion-rules.md` first, never copied text.

Namespace `ProGriddle.Games.Dominion`, folder `src/ProGriddle/Games/Dominion`. Run file `run/run-dominion.p` with `Arcade: Dominion | ...` and `Category: Cards`. Needs only Core and Engine, so it stays headless testable.

## Quality bar

The owner wants this to feel like a professional, shipped game, as good as the pixel canvas allows. That shapes the plan:
- The art brief (`dominion-art-brief.md`) asks the designer for a style guide, every interactive state, motion with timings and easing, a possible larger canvas (up to 960 x 600) and a self critique.
- Phase 2 is not done at "playable": it includes the "cannot" feedback and hint bar, hover and zoom, eased card moves, the shuffle, buy and trash effects, and a title, setup and end flow that feel finished.
- The canvas size is not fixed until the designer answers, so the painter takes it from `DominionLook` rather than hard coding 640 x 400.
- Brain pacing, log and animation speed are tuned by playing, and phase 4 includes a pass for rough edges (alignment, text clipping, every state) checked with preview BMPs at 1x.

## Layout model

The screen shows one player's area at a time, as a well liked online version does, which keeps 4 players readable: a player list column at the side (name, score, turn marker, hand count) where a click selects the viewed player (`DominionUi:ViewedSeat`), the 7 fixed piles in two narrow columns on the left, the 10 kingdom piles in a 5 by 2 grid in the middle, a status bar ("1 ACTION | 1 BUY | coin 0") with a hint line under it and a phase button (END ACTIONS, END BUYS) at its end plus AUTOPLAY TREASURES, the trash top right, the viewed player's hand, deck, discard and played cards below. The table cards show only title, picture, cost and count; a button opens a separate supply details screen (`FootballMode`-style `DominionMode:Details`) with the 10 kingdom cards at full size and their rules text, also reachable from setup, and hovering or right clicking a card still zooms it. This is a layout reference only: the look, art and text are the designer's own. The human's hand is hidden or dimmed while an opponent is viewed, and a computer's hand is never shown.

## Design decisions

- **Turn based, mouse first.** `DominionGame` is an `ITurnBasedGame` plus `IAnimated`, so the clock paces the computer players' moves. Keys are a fallback for every click.
- **State in one object, rules in static helpers**, like Football Manager and Rogue: `DominionWorld` holds everything (supply piles, trash, each player's deck, hand, discard, play area, durations, the turn state). Helpers: `Turn`, `Supply`, `Deals`, `Scoring`, `Attacks`.
- **Cards are data plus effects.** `CardKind` enum (one name per card, `INTEGER(CardKind:Smithy)` goes into the piles). `CardInfo` holds cost, types and the short text for each. Behaviour is an `ICardEffect` class per card, found through a `CardCatalog` by kind. No card is special cased in the turn code.
- **Pending choices.** A card that must ask ("trash up to 4", "gain a card costing up to 4", an attack that makes others discard) puts a `PendingChoice` on the world: who answers, what kind (`ChoiceKind` enum), the legal options and the min and max picks. The turn does not move on until it is answered. The human UI and the brains answer through the same `Choose` call, so rules never know who is playing.
- **Reactions.** Attacks ask each other player for a reaction first (`CardKind:Moat` style), as a pending choice.
- **Brains behind `IBrain`.** One method for each decision: `ChooseAction`, `ChooseBuy`, `AnswerChoice`. Brains are made in the run file only. All randomness (shuffle, kingdom pick, brain tie breaks) goes through the injected `IRandom`, so every test is deterministic with `SeededRandom` or `ScriptedRandom`.
- **Layout.** A 640 x 400 pixel canvas, `PixelFont` text (cannot draw text inside a batch, so pictures first, text after). Cards are drawn once into `Sprite`s per kind and per size and reused. No allocation inside per cell loops.
- **Game log.** `DominionLog` keeps the last N lines ("Rich plays Smithy, draws 3"), shown on screen so the computer turns can be followed.
- **Save.** None in v1 (a game is short). Settings only: player count, kingdom mode, computer level, computer pace.

## Phases

### Phase 1: rules, no picture
- `dominion-rules.md`: the turn (action, buy, cleanup), the supply sizes for 2, 3 and 4 players, the end of game, tie break, the reshuffle rule, and the exact wording of each card in the starter set.
- `DominionWorld`, `Player` state, `Supply`, `Turn` (phases, counts of actions, buys, coins), `Scoring`, `GameEnd` check.
- The enums: `CardKind`, `CardType`, `TurnPhase`, `ChoiceKind`.
- Basic cards: Copper, Silver, Gold, Estate, Duchy, Province, Curse.
- Starter kingdom of 10, picked to exercise every mechanic once: Cellar (discard and draw), Moat (draw and reaction), Village (+actions), Woodcutter (+buy, +coins), Smithy (draw), Militia (attack), Remodel (trash and gain), Workshop (gain), Market (all four plus), Council Room style (draw, buy, helps others).
- `IBrain` and the first brain, `BigMoneyBrain` (treasure and points by thresholds, plus a draw card).
- Tests for every public method; tests for every card with a hand built scene (`SetHand`, `SetDeck`, `SetSupply`, `GiveTurn`); a full game test of two Big Money brains that must end, with identical results from the same seed.
- Done when: `tools/preview-dominion.p` plays a seeded game headless and prints the log and the final scores.

### Phase 2: the screen and the human player
- `docs/design/dominion-art-brief.md` for the designer (look, card frames, the coin icons, the supply layout), then `docs/design/dominion-art.md` comes back and `tools/gen-dominion-art.py` generates `DominionTint`, `DominionLook`, `DominionSprite` and `DominionArt` (never edited by hand).
- `DominionPainter` and `DominionScreens` (title, setup, table, the choice dialog, the end screen with scores).
- `DominionInput` and `DominionUi`: click a card in hand to play it, a supply pile to buy it, End Turn, and the choice dialog's options. Keys 1 to 9 for the hand, B for buy, E for end turn, Enter to confirm a choice.
- `HumanBrain`-less design: the UI holds the human's pending answers and calls the same `Choose` the brains use.
- Computer turns animate step by step (`Highlights`-like timeline: the card flies to the play area, a pause, the effect shown).
- `tools/preview-dominion.p` draws a scenario into a BMP (title, table, a choice, the end screen).
- Done when: James can play a whole game against two computer players in the real window.

### Phase 3: more computer players and more cards
- Brain levels picked at setup: Big Money (easy), a per card buy list brain for each kingdom (the "Engine" brain: buys villages and draw until a threshold, then money and points), and a "Cautious" brain that plays attacks first and avoids curses.
- Optional level three: a short rollout brain that tests each buy by simulating a few of its own turns from a shuffled guess of its deck (the only information it may use is public plus its own hand; hidden cards stay random). Run in slices so the UI stays responsive.
- A brain tournament test script (`tools/brain-arena.p`) that plays N seeded games and reports win rates, so brain changes are measured, not guessed.
- More cards in groups: Gardens (score by deck size), Feast and Throne Room style cards (play another card), Witch (curses), Library, Bureaucrat, Thief, Spy, Mine, Moneylender, Festival, Laboratory, Chapel, Adventurer. Each card with tests and a line on the game page. A random kingdom of 10 from the set, or a named preset, picked at setup.
- Adding a card must be only: one `CardKind` member, one `CardInfo` entry, one effect class, one test class, its art. The plan fails if it needs edits in `Turn`.
- Done when: the arena shows the harder brains beat Big Money clearly, and the kingdom picker works.

### Phase 4: polish and docs
- Durations and extra rule cards if wanted, sound (the `ICueSource` route: card play, buy, shuffle, game end), a speed setting for the computer pace, a hint line that says why a click is not allowed.
- `docs/games/dominion.md` (controls, settings, the kingdom, every card, the brain levels, the design notes), the README link, the CLAUDE.md commands line, the arcade entry and its window smoke test `tools/gui-smoke-dominion.ps1`.

## Risks and answers

| Risk | Answer |
|---|---|
| Card rules are many small special cases | One `ICardEffect` per card, tested alone; the turn code never names a card |
| Choices interrupt effects midway | `PendingChoice` on the world; effects are written as steps that resume after an answer, and a test per ask |
| Text unreadable on the pixel canvas | Preview BMPs first; cards drawn large for the hand and small in the supply, with a zoom (hover or right click) for any card |
| Computer turns feel too quick or too slow | One pace setting, the log always shows what happened |
| Infinite loops from a brain that never ends its turn | The turn has a step limit per turn; a brain that exceeds it is ended and the world raises `GridException` in tests |
| Class variable limit (32000 bytes) | Piles as small integer arrays, card data in a MEMPTR or a table, not many large EXTENTs |
| A copyrighted game | Names kept for now by the owner's choice; rename (enum members, text and art) before any publishing |

## Testing

- `tools/run-tests.ps1 -Folder "Games/Dominion"` for the game's tests.
- Each rule helper and card has its own test class; one game level test plays whole seeded games for 2, 3 and 4 players.
- Run the layering and conventions checks after each phase.
- ABL keywords to avoid here (the usual offenders): `Buy` is fine, but `Hand`, `Deck`, `Pile` and `Play` are fine too; watch `Trash` (fine), `Gain`, `Count`, `Value`, `Cost`, `Name`, `Text`, `Type`, `Phase` and `Choice` (the last is used by inputs already, so check), `Discard` and `Draw` before using them as method names.

## First steps when we start

1. Write `dominion-rules.md` and get the card wording agreed.
2. Phase 1 in small commits: enums, world and supply, turn phases, scoring, first cards one at a time, brain, game test.
3. Write the art brief for the designer while Phase 1 is built, so the art arrives for Phase 2.
