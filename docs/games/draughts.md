# Draughts

Status: built, played and tested. The first look (a grid of coloured cells) was played and liked; the modern look below, the style push and the mistake measure were added after that and have been checked headless (tests, and pictures drawn by `tools/preview-draughts.p`) but not yet in the real window.

English draughts (American checkers) against a computer that learns who it is playing. Draughts is a solved game, so a computer that always plays its best would never lose. Humans make mistakes, so this computer does not try to win: it works out how well you play and plays at that strength, so that you win about half your games. It also keeps a profile of how you play (your style, your habitual openings, your record) and shows it on a screen of its own.

## Playing it

From the repository root:

```
"C:\Progress\OpenEdge\bin\prowin.exe" -T "%TEMP%\ProGriddle" -l 1024 -p tools/launch.p -param "run/run-draughts.p"
```

Or press the Draughts button in the Cookoff. Optional entries after the program name: a settings file (`default` for `%APPDATA%\ProGriddle\settings.json`), a number of seconds after which the window closes by itself, and a seed for the computer's choices.

### The rules

- Pieces move one square diagonally forward on the dark squares. Black moves first, and Black is at the top in the usual numbering, but your pieces are always drawn at the bottom of the board.
- **A capture is compulsory.** A piece next to an enemy piece with an empty square behind it must jump it, and must go on jumping while it can. When any capture is possible you may only move a piece that can capture. If there is a choice of captures you may take any of them.
- A man that reaches the far row becomes a king and its move ends there. A king moves and jumps both ways, one square at a time.
- Captured pieces stay on the board until the move ends, so a piece cannot be jumped twice in one move.
- You lose when it is your turn and you have no legal move (no pieces, or all blocked).
- The game is drawn after 80 half moves in a row (40 each) with no capture and no man moved.

### Controls

| Input | What it does |
|---|---|
| Left click on your piece | Pick it up. The squares it can go to get a green dot |
| Left click on a lit square | Make the move. The computer replies at once |
| Clicks, one per landing square | A jump that goes on is made one hop at a time. Click each square in turn and the move is made on the last one |
| Right click | Put a picked piece back |
| Takeback button or U | Undo your last move and the computer's reply (not once the game is over). What the computer learned from the move stays learned |
| Profile button or P | Show what the computer knows about you |
| Forget button or X | Erase the profile. The first press only asks, the second erases |
| You play box | Black (first) or White. Choosing starts a new game on that side. As White the computer moves first |
| F2 or the New game button | A new game on the same side |

The status line shows whose move it is, the pieces on each side, the computer's current level, your record and the last move. A notice over the board says why a click was refused ("You must capture", "That is not a legal move").

## How the computer matches you

The computer has one number, its level, from 0 to 100. Everything about how it plays comes from that number, and after every game the number moves towards the point where you win half your games.

**Playing at a level** (`AdaptiveOpponent`). The computer scores every legal move with a search (`DraughtsSearch`, material, men advanced, the centre and the back row, looking ahead from 1 to 6 half moves by level). It then picks a move at random, weighted by how good each move is: the weight of a move is e to the power of minus (its score behind the best) over a temperature that falls as the level rises. At level 100 it nearly always plays its best move. At level 0 it looks one move ahead and often plays a worse one, the way a beginner does. In between it makes the kind of mistakes a middling player makes, not random ones, because the weak moves are the ones that look nearly as good.

**Moving the level** (`DraughtsProfile:RecordGame`). A win for you raises the level, a loss lowers it, a draw leaves it. The step is big at first, so a new player is found quickly (24 points for the first game), and settles at 6 points after nine games, so one lucky win does not throw it. A new player starts at level 30. The level is kept as a decimal so small changes are not lost.

**Measuring your mistakes** (`DraughtsSearch:MoveLoss`, `DraughtsProfile:AverageLoss`). Wins and losses are a slow signal: it takes many games to tell a level 40 player from a level 60 one. So every move you choose (apart from forced ones) is also compared with the best move a 3 half move search finds, and the shortfall, in hundredths of a man (one disastrous move counts as at most three men), is kept as a running average over about your last 40 moves. `DraughtsProfile:LevelForLoss` turns the average into the level of a computer that gives away as much per move. After each game the level is pulled towards that level, by up to half the gap once 60 moves are measured, and the result moves it less in proportion (the swing is scaled by one minus half the weight). The profile screen says it in words: "You give away about 0.12 of a man a move, like a level 55 player."

The table behind `LevelForLoss` comes from `tools/calibrate-draughts.p`, which plays the computer against itself at each level and measures the same shortfall: 30.2, 25.2, 12.7, 5.7, 6.8 and 5.4 for levels 0, 20, 40, 60, 80 and 100. The measure only looks 3 half moves ahead, so levels 60 to 100 look alike to it (which is why the table is smoothed to 5, 6, 8, 13, 25 and 30). It cannot tell a strong player from a very strong one, so the measure is capped at level 65 (`DraughtsProfile:MeasureCap`): a player who measures at or above it is shown as "like a level 65 or better player", the measure can pull the level up to 65 but never pulls it down from there, and the result alone decides beyond that. Without the cap, a stand-in human at level 60 measured as level 86 and the computer was pulled to 91, well past them.

**Learning your style** (`DraughtsProfile:Observe`). Every move you choose, except a forced one (only one legal move says nothing about you), is scored on six traits, each kept as a running average of about your last 30 moves from -1 to +1:

| Trait | A high value means |
|---|---|
| Runs advanced pieces forward | You move pieces far up the board |
| Fights for the centre | Your moves land near the middle |
| Guards the back row | You keep your back row pieces at home |
| Hugs the edges | Your moves end on the sides |
| Plays safe | After your move the computer has nothing to capture |
| Chases kings | You crown quickly and push men towards the far row |

The first three moves of every game are also counted, so the profile knows your habitual openings. The profile screen shows all of it in words, as bars, with the openings and the level after each game (W you won, L you lost, D a draw). The computer's confidence in the picture is the moves seen over the moves seen plus 6, so it grows quickly and never reaches 100%.

**Playing to your style** (`DraughtsStyle`). The traits also steer the computer. After the search has scored the moves, each score is nudged by up to 15 hundredths of a man (a seventh of a man, so it only decides between moves the search finds nearly equal) for how well the position suits the player least:

| Your habit | The computer prefers |
|---|---|
| Does not fight for the centre, or hugs the edges | Moves that put more of its men in the centre |
| Gives up the back row early | Moves that advance its men, to break through |
| Pushes forward, or chases kings | Moves that keep its own back row men at home |

The nudge is the change in how much the computer likes the position from before the move to after it, scaled by how strong the habit is and by how sure the computer is (its confidence), so a new player is met with no style push at all.

### Does it converge

`tools/simulate-draughts.p` plays the adaptive computer against a stand-in human of a fixed level, with no window: `_progres -b -T "%TEMP%\ProGriddle" -p tools/simulate-draughts.p -param "humanLevel|games|seed"`. It takes minutes, because every move is a real search. The result is under Tuning.

## Settings

The window saves `draughts.side` (Black (first) or White) and its own `window.*` values. The profile is under `draughts.profile.` in the same file:

| Key | What it holds |
|---|---|
| `games`, `wins`, `losses`, `draws` | The record |
| `moves` | How many of your moves the computer has learned from |
| `level` | The computer's level, 0 to 100, as a decimal |
| `loss`, `lossmoves` | The average mistake per move, in hundredths of a man, and how many moves it is from |
| `history`, `outcomes` | The level after each of the last 40 games, and a letter W, L or D for each |
| `openings` | Your first three moves of each game and how often, such as `11-16:6,9-13:4` |
| `trait.advance`, `.centre`, `.backrow`, `.edges`, `.safe`, `.kings` | The six traits, -1 to +1 |

A missing or damaged key reads as its starting value. Forget (twice) resets all of them.

## How it uses the framework

| Part | Used here |
|---|---|
| Archetype | Turn based: `DraughtsGame` implements `ITurnBasedGame` on `AbstractGame`. `Turn` counts half moves |
| Grid | 8 x 8 on an `ArrayStore` with two layers: `piece` (0 empty, 1 black man, 2 black king, 3 white man, 4 white king) and `view` (what to draw, see `DraughtsViewCode`). The board is rotated half a turn when you are Black so you are always at the bottom |
| Controller and window | `TurnController` and the generic `GameWindow`. `DraughtsInput` describes the game to it through `IGameInput`, and through `IGameOptions` for the side box |
| Drawing | `GridView` with a palette and glyphs per `view` value (a disc for a man, a queen for a king) |
| Randomness | `SeededRandom` through `IRandom`, only for the computer's choice |
| Settings | `JsonFileSettings`, read and written by `DraughtsProfile` through `ISettings` |

Source: `src/ProGriddle/Games/Draughts/`. The composition root is `run/run-draughts.p`.

| Class | Job |
|---|---|
| `DraughtsRules` | The rules and nothing else, all static, on a position of 32 digits: legal moves, compulsory and multiple jumps, kings, playing a move. Moves are strings such as `11-15` and `22x15x8` |
| `DraughtsSearch` | The look ahead and the evaluation, bounded by a node limit so a move always takes a fraction of a second |
| `IDraughtsOpponent` and `AdaptiveOpponent` | The computer's side: it asks an `IPlayerModel` for the level and plays at it |
| `IPlayerModel` and `DraughtsProfile` | What is learned about you: the level, the record, the six traits, the openings |
| `DraughtsGame` | The position, picking and moving, the computer's reply, takeback, the end of the game, the grid |
| `DraughtsInput` | The `IGameInput` and `IGameOptions`: the status line, commands, notices, the side box |
| `DraughtsReport` | The text of the profile screen |
| `DraughtsStyle` | The small push the player's style gives to the computer's choice of move |
| `DraughtsPainter`, `DraughtsArt`, `DraughtsLayout` | The picture: the canvas painter, the shaded discs and crown worked out from shapes, and where everything is in pixels |
| `DraughtsLook`, `DraughtsTint`, `DraughtsViewCode`, `DraughtsResult`, `DraughtsFactory` | The colours (an enum of named tints), the view codes of the game's own grid, how a game ended, building the grid and game |

## Tests

All under `tests/ProGriddle/Games/Draughts/`. Run them with `powershell -NoProfile -ExecutionPolicy Bypass -File tools/run-tests.ps1 -Folder "Games/Draughts"`.

| Test class | What it proves |
|---|---|
| `DraughtsRulesTests` | The board numbering, the opening moves of both sides, compulsory capture, multiple jumps, no backwards jumps for men, kings, crowning ending a move, playing a move, the captured squares |
| `DraughtsSearchTests` | The evaluation is level at the start and rewards material, one score per move, a move that loses a man scores lower at two moves deep, the node limit stops the search early |
| `AdaptiveOpponentTests` | The depth and temperature at each level, a strong computer never walks into a trap and a weak one sometimes does, forced moves, determinism, only legal moves |
| `DraughtsProfileTests` | The level moves the right way and stays between 0 and 100, the swing settles, the record and history, forced moves teach nothing, each trait, the openings, confidence, forgetting, damaged settings |
| `DraughtsGameTests` | The board drawn both ways up, picking and targets, a jump made one hop at a time, compulsory capture notices, winning, losing, the draw, takeback, the computer moving first as White, illegal opponent moves caught |
| `DraughtsInputTests` | The status line in every state, the side option, the commands, forget needing two presses, notices |
| `DraughtsStyleTests` | Each habit gives the push described, none without confidence, half with half, never more than 15, White judged from its own end |
| `DraughtsPainterTests`, `DraughtsArtTests`, `DraughtsLayoutTests` | Pixels of the canvas: the squares, the pieces, the picked piece and its dots, the last move, the footer bar, the result plate; the discs and the crown; the click to cell mapping |
| `DraughtsReportTests`, `DraughtsLookTests`, `DraughtsFactoryTests` | The profile text, the tints, what the factory builds |
| `FixedModel`, `ScriptedDraughtsOpponent`, `CountingRenderer`, `DraughtsBoards` | Test doubles and a helper that builds a position from `"14:1,18:3"` (square, piece) |

## The look

The picture is drawn by `DraughtsPainter` on a 320 x 346 pixel canvas (`DraughtsLayout`: 36 pixel squares, a 16 pixel margin and a footer) that the window scales to fill itself, the same way Snake and Tetris do. A click arrives as a pixel of the canvas and `DraughtsInput` turns it into a board cell with `DraughtsLayout:CellOfPixel`. The look is flat and cool (`DraughtsLook`, colours named in the `DraughtsTint` enum): slate and pale blue squares on a dark page, discs shaded with a soft light from the top left, a darker rim, a thin inner ring and a soft shadow, a gold crown on a king, an amber square under the picked piece (whose shadow is longer, as if it were lifted), a dot on every square it can go to, a teal tint on the squares of the last move, small square numbers on the empty squares (so a move such as 11-15 can be found), and a footer with who you are and the computer's level as a bar. When the game ends the board is dimmed with the result on a plate. The discs are worked out from shapes by `DraughtsArt` (the edge is blended into the colour of the square it sits on, so every piece is one stamp made for one square colour) and are made the first time they are needed. `tools/preview-draughts.p` draws a scenario (start, pick, mid, won, lost) into a BMP with no window.

## Checking the window

There is no window smoke test yet. The first look was played and liked; the new look has only been checked in pictures. The next time it is played, check:

- [ ] The board is easy to read, the black and white pieces are easy to tell from each other and from the squares, and a king is clearly not a man.
- [ ] The picked piece and the lit target squares are easy to see, and the trail of the last move helps.
- [ ] A jump that goes on is natural to click through.
- [ ] The computer's reply is quick enough (a fraction of a second) that the window does not seem to freeze.
- [ ] The Profile screen fits and its bars line up in the dialog font.
- [ ] Choosing White starts a game where the computer has already moved.

## Tuning

The first run of the simulation (before the mistake measure and the style push), a stand-in human at level 60 and the computer starting at 30, 15 games alternating sides: the computer's level went 54, 54, 74, 74, 58, 72, 72, 62, 54, 60, 54, 54, 60, 60, 54, so after the first few games it stayed within a few points of the human's 60, and the human's record was 5 wins, 5 losses and 5 draws. Two engines of equal strength draw a lot, which a person will do less. The run is one seed, so treat it as a sanity check, not a measurement.

The second run, with the mistake measure (capped at 65) and the style push, same stand-in and seed family, 11 games: the computer's level went 51, 55, 50, 66, 58, 69, 69, 69, 69, 66, 66, so it stayed between 50 and 69 against the human's 60, and the human's record was 4 wins, 3 losses and 4 draws. Again one seed, a sanity check only.

Everything that decides how the computer feels is a number in one place: `AdaptiveOpponent` (the depth for a level, the temperature for a level), `DraughtsProfile:RecordGame` (the starting level 30 and the swing 24 settling to 6) and the evaluation in `DraughtsSearch:Evaluate`. The simulation is the way to try a change.

## Design notes

- **The rules are strings.** A position is 32 digits and a move is `11-15` or `22x15x8`. That reads well in tests and in the settings, and is fast enough for the search because ABL string handling does not allocate objects in the loop. The price is that the search is not deep: 1 to 6 half moves, with a node limit so one move costs a fraction of a second on the UI thread.
- **Matching strength is the heart of it.** Level is the only knob the game turns, and it is turned by results, which is the one thing that is certain to be measured. The six traits are a second source: they are recorded and shown now so the picture builds up from the first game.
- **Style is a tie breaker, not a plan.** The push is small on purpose, so the computer never gives up a real advantage to suit a style. Playing to a player's weakness properly (setting traps for someone who leaves pieces hanging, say) needs a deeper look than the search has.
- **Mistakes and results are both used.** The mistake measure finds your level quickly but cannot tell strong from very strong (see above), and the result is slow but is the thing that is actually wanted (about half wins), so the level uses both.
- **Takeback does not unlearn.** The computer keeps what it saw in a move you took back, so taking back moves is a cheap way to look like a better player than you are for a few moves, but the level only moves on results.
- **Draws.** 80 quiet half moves is a draw (a common tournament rule is 40 moves each). Threefold repetition is not detected, so a shuffle ends by the quiet moves rule.
- The status line carries the state so that scripts can read it from the window title.
