# ProGriddle

[![Checks](https://github.com/jdpjamesp/ProGriddle/actions/workflows/checks.yml/badge.svg)](https://github.com/jdpjamesp/ProGriddle/actions/workflows/checks.yml)

**Allowing you to cook up new grid based games easily.**

ProGriddle is an OpenEdge ABL object oriented framework for games played on a rectangular grid. Think of it as the griddle: it gives you the hot, flat surface (the board, the storage, the rules for edges and neighbours, the game loop, a window and saved settings), so all you bring is the recipe, the rules of your game.

- Written in OpenEdge ABL (OO), for OpenEdge 12.8 on Windows, with a WinForms window through the ABL .NET bridge.
- Game logic never touches the screen, so every game runs under plain batch tests with no window at all.
- Every piece is unit tested with ABLUnit. The window is checked by a script that drives the real thing.

This page documents the framework and how to create a new game with it. Each game that has been built has its own page, linked at the [end](#games).

## Screenshots

The ProGriddle Cookoff, the window that lists every game and starts the one you pick:

![The ProGriddle Cookoff, with a button for each game](assets/screenshots/cookoff.png)

The games, each with its own page (click a picture):

| | | |
|:---:|:---:|:---:|
| [<img src="assets/screenshots/tetris.png" width="260" alt="Tetris">](docs/games/tetris.md)<br>Tetris | [<img src="assets/screenshots/snake.png" width="260" alt="Snake">](docs/games/snake.md)<br>Snake | [<img src="assets/screenshots/asteroids.png" width="300" alt="Asteroids">](docs/games/asteroids.md)<br>Asteroids |
| [<img src="assets/screenshots/spaceinvaders.png" width="220" alt="Space Invaders">](docs/games/spaceinvaders.md)<br>Space Invaders | [<img src="assets/screenshots/life.png" width="300" alt="Conway's Game of Life">](docs/games/life.md)<br>Conway's Game of Life | [<img src="assets/screenshots/minesweeper.png" width="300" alt="Minesweeper">](docs/games/minesweeper.md)<br>Minesweeper |
| [<img src="assets/screenshots/battleships.png" width="300" alt="Battleships">](docs/games/battleships.md)<br>Battleships | [<img src="assets/screenshots/2048.png" width="300" alt="2048">](docs/games/2048.md)<br>2048 | [<img src="assets/screenshots/blastbuddies.png" width="300" alt="Blast Buddies">](docs/games/blast-buddies.md)<br>Blast Buddies |
| [<img src="assets/screenshots/foreach.png" width="220" alt="FOR EACH">](docs/games/foreach.md)<br>FOR EACH | [<img src="assets/screenshots/centipede.png" width="220" alt="Centipede">](docs/games/centipede.md)<br>Centipede | [<img src="assets/screenshots/xevious.png" width="220" alt="Xevious">](docs/games/xevious.md)<br>Xevious |
| [<img src="assets/screenshots/rogue.png" width="300" alt="Rogue">](docs/games/rogue.md)<br>Rogue | [<img src="assets/screenshots/cuber.png" width="300" alt="Cuber">](docs/games/cuber.md)<br>Cuber | [<img src="assets/screenshots/footballmanager.png" width="300" alt="Football Manager">](docs/games/footballmanager.md)<br>Football Manager |
| [<img src="assets/screenshots/dominion.png" width="300" alt="Dominion">](docs/games/dominion.md)<br>Dominion | | |

The pictures are taken by `tools/take-screenshots.ps1`, which plays each game for a moment and saves its window to `assets/screenshots`. The pictures of Centipede, Xevious, Rogue, Cuber and Dominion were drawn without a window by their preview tools (`tools/preview-centipede.p`, `tools/preview-xevious.p`, `tools/preview-rogue.p`, `tools/preview-cuber.p`, `tools/preview-dominion-table.p`), so they show the game's own picture without the window frame.

## Contents

- [Screenshots](#screenshots)
- [Requirements and quick start](#requirements-and-quick-start)
- [How it fits together](#how-it-fits-together)
- [The building blocks](#the-building-blocks)
- [The Cookoff](#the-cookoff)
- [Creating a new game](#creating-a-new-game)
- [Testing and tools](#testing-and-tools)
- [More documentation](#more-documentation)
- [Licence](#licence)
- [Games](#games)

## Requirements and quick start

- OpenEdge 12.8 or higher on Windows. R-code is tied to the OpenEdge version, so build from source.
- `prowin` for the window and `_progres -b` for batch tests. The install location comes from `$env:DLC`, defaulting to `C:\Progress\OpenEdge`.
- PowerShell for the helper scripts. If scripts are blocked, run them as `powershell -NoProfile -ExecutionPolicy Bypass -File <script>`.

There is no build step: ABL source is compiled when it is run. Every launch passes `-T`, OpenEdge's temp file folder, so the session's temp files go to `%TEMP%\ProGriddle` (or `C:\temp` when `TEMP` is not set) and not into the repository. `cookoff.bat`, the Cookoff's own launches and every script in `tools` do this for you and create the folder; if you start prowin by hand with `-T`, create the folder first. From the repository root:

```
powershell -NoProfile -ExecutionPolicy Bypass -File tools/run-tests.ps1 -All
"C:\Progress\OpenEdge\bin\prowin.exe" -T "%TEMP%\ProGriddle" -l 1024 -p tools/launch.p -param "run/run-life.p"
```

The first runs every test (plain and WinForms). The second opens the Life game. `tools/launch.p` sets the PROPATH and then runs the program you name, which is how every window program is started.

**The quickest way to play is `cookoff.bat`.** Double click it in the repository root (or run it from any folder) and the Cookoff opens: one window with a button for every game. It finds your OpenEdge install from the `DLC` environment variable (or uses `C:\Progress\OpenEdge`), keeps OpenEdge's temp files out of the repository, and needs no other setup. If it cannot find `prowin.exe` it says so and tells you to set `DLC`. [The Cookoff](#the-cookoff) describes the window.

Project setup for VS Code: `openedge-project.json` defines the PROPATH for the OpenEdge extension (`src`, `tests` and `run`). The extension also reads your OpenEdge install path from `.vscode/settings.json`, which is not committed because it is machine specific. Create it with:

```json
{
  "abl.configuration.runtimes": [
    { "name": "12.8", "path": "C:\\Progress\\OpenEdge", "default": true }
  ]
}
```

## How it fits together

Source lives under `src/ProGriddle`, one folder per namespace, one class per file. The layers only depend downwards:

```
 run/*.p                composition roots: the only place concrete classes are wired together
    |
 ProGriddle.Games.<Game>    a game's rules      depends on Core and Engine only
 ProGriddle.UI.WinForms     the window          depends on Core, Engine, UI.Text. The only layer that uses .NET
 ProGriddle.UI.Text         text renderer, fake clock, for tests
 ProGriddle.UI.Audio        the Windows sound player   depends on Core and Engine. No game may use it
    |
 ProGriddle.Engine          game contracts, controller, clock, settings    depends on Core
    |
 ProGriddle.Core            grid, cell stores, topology, shapes            depends on nothing
```

`tools/check-layering.ps1` enforces this (it also runs in GitHub Actions and needs no OpenEdge install). A game never refers to the window and never to another game, which is what lets it run in tests with no GUI.

| Folder | Holds |
|---|---|
| `src/ProGriddle/Core` | `Coord`, `Shape`, `Grid`, the cell stores, topologies, neighbourhoods, `IRandom` |
| `src/ProGriddle/Engine` | `IGame`, `AbstractGame`, `GameController`, `TurnController`, `IClock`, `IGridRenderer`, `IGameInput`, settings, the sound pieces (`ToneSynth`, `SoundBank`, `ISoundPlayer`, `ICueSource`, `SoundRenderer`), and for a screen of text on a pixel canvas `AsciiFont` (every ASCII character as an 8 x 14 bitmap, generated by `tools/gen-ascii-font.ps1`) and `AsciiPen`, and `IModifierKeys` (an input that wants to know whether Shift is down), and for the real time games that draw their own picture `PixelCanvas` (a grid of single colour cells with batched drawing, tints and a scrolling background), `PixelStamp`, `TextStamp` and `PixelFont` (sprites and the 5 x 7 text), and `ColourMath` |
| `src/ProGriddle/UI/WinForms` | `GameWindow`, `GridView`, `WinFormsGridRenderer`, `WinFormsClock`, `KeyMap` |
| `src/ProGriddle/UI/Text` | `TextGridRenderer`, `FakeClock` |
| `src/ProGriddle/UI/Audio` | `WaveOutPlayer` and `WinMm.p`, the Windows sound player. See [Sound](docs/framework/sound.md) |
| `src/ProGriddle/Games/<Game>` | One folder per game |
| `run` | One `run-<game>.p` per game |
| `tests` | The same folder layout as `src`, `*Tests.cls` |
| `tools` | Scripts: tests, layering check, compile check, window smoke tests |
| `docs` | Deeper notes and the game pages |

## The building blocks

### Grid and cells

A `Grid` has a width, a height, a **cell store**, a **topology** and a **neighbourhood**. Cells are plain integers, never objects, so the framework stays fast.

- `x` and `y` start at 0 and the cell index is `(y * width) + x`.
- A store holds one or more named **layers** of integers, for example Minesweeper's `mine`, `revealed`, `flag` and `adjacent`. Layer names are letters, digits and underscores, start with a letter, and must not be `x` or `y`. Resolve a name once with `LayerIndex` and use the number in loops.
- Every layer starts at 0, and 0 means empty. What the numbers mean is up to the game.
- Anything out of range throws `GridException`. The framework never returns a magic value.

### Cell stores

Three interchangeable stores implement `ICellStore`, and the same contract tests run against all of them. A game picks the one that suits it.

| Store | Holds | Use it for |
|---|---|---|
| `ArrayStore` | All layers in one `MEMPTR`, 4 bytes a cell | Crowded boards, large boards, anything fast |
| `SparseStore` | Only the non zero cells, in a temp table | Big boards that are mostly empty |
| `TableStore` | One temp table record per cell with a named field per layer, up to 100,000 cells | Small boards that want readable, queryable fields: Minesweeper, Battleships, Tetris |

All three offer the same operations: read and write by x, y or index, fill a layer, count cells with a value, `Duplicate` and `CopyFrom` (including between different store types), shape stamping and collision tests (`CanPlace`, `Stamp`, `Erase`), and the row operations a Tetris style game needs (`IsRowFull`, `ClearRow`, `ShiftRowsDown`). Call `Dispose` when you have finished with a store; stores backed by memory free it there. See [Performance notes](docs/framework/performance.md) for how the choice was made.

### Shapes

`Shape` is an immutable set of cell offsets, with `Rotate` (90 degrees clockwise), `Flip`, a bounding box and a text form (`"XX/.X"`). It is shared by patterns, ships and pieces. Shapes are always normalised so their top left corner is (0, 0).

### Edges and neighbours

A topology says what happens at the edge of the board and a neighbourhood says which cells are neighbours:

- `BoundedTopology` (edges are walls) and `ToroidalTopology` (edges wrap round).
- `MooreNeighbourhood` (8 cells), `VonNeumannNeighbourhood` (4 cells) and `CustomNeighbourhood` (any list of offsets).
- `Grid:GetNeighbourIndexes(x, y, array)` fills an array you supply, returns how many neighbours there are, and allocates nothing.

Each distinct neighbouring cell is listed once, and a cell is never its own neighbour. That only matters on a wrapped board small enough for offsets to land on the same cell:

| Board | Moore neighbours of a cell | Von Neumann neighbours |
|---|---|---|
| 1 x 1 wrapped | 0 | 0 |
| 2 x 2 wrapped | 3 | 2 |
| 1 x 5 wrapped | 2 (the cells above and below) | 2 |
| 3 x 3 wrapped | 8 | 4 |
| 1 x 1 or 2 x 2 bounded | 0 or 3 | 0 or 2 |

### Games, the controller and the clock

A game implements `IGame` and is one of three kinds:

| Kind | Interface | Example |
|---|---|---|
| Steppable: the whole grid updates at once | `ISteppableGame` (`Step`, `Generation`) | Life |
| Turn based: a move is validated and applied | `ITurnBasedGame` (`Turn`) | Minesweeper, Battleships |
| Real time: advanced by a clock, whether or not the player acts | `IRealTimeGame` (`Paused`, `Tick`) | Tetris |

`AbstractGame` supplies the name, the grid, the over flag and the counter. `GameController` ties a steppable game to an `IGridRenderer` and an `IClock`: Start, PauseGame, StepOnce, Reset, SpeedUp, SlowDown (`GameCommand`), with six speeds and a redraw after every change. It stops the clock itself when the game is over. `TurnController` does the same for a turn based game, which has no clock and no stepping: only a new game (Reset) and a redraw (Refresh). `RealTimeController` binds a real time game to a renderer and a clock: each clock tick passes the milliseconds that really went by to the game's `Tick`, and it redraws only when `Tick` says something changed. It is built paused, so call `Start`; `PauseGame` stops the clock and sets the game's `Paused` flag, `Reset` starts a new game and runs it, and the clock stops by itself when the game is over. All three implement `IGameController`, which is all the window needs to know. Its `Steppable` says whether the game has stepping and a speed (Life) and `Pausable` whether it has a clock to start and stop (Life and any real time game, not a turn based one): the window shows the Start and Pause button when the game is pausable, and the stepping and the speed slider only when it is steppable. A turn based or real time game keeps its moves as its own methods (Minesweeper has Reveal, ToggleFlag and Chord, Tetris has MoveLeft, RotateClockwise and HardDrop) and the window reaches them through `IGameInput`.

A turn based game can hold more than one board in its one grid: Battleships keeps the computer's waters, a divider and your own fleet side by side, and works out which board a click is on. A game can also use an opponent of its own (Battleships has `IBattleshipsOpponent`, with a hunt-and-target computer player). A game that needs a timer takes an `IClock` of its own. Minesweeper counts seconds from one, and the same clock tells the window to refresh the status line.

`IClock` is a source of ticks. `WinFormsClock` wraps a Windows timer; `FakeClock` is advanced by hand, so games that depend on time are deterministic in tests. `IRandom` is the only source of randomness: pass a `SeededRandom` and a test gets the same board every time.

### Settings

`ISettings` keeps named values that outlive a session (window size, speed, a game's options). Keys are namespaced by game, like `life.speed`. Reading never fails: a missing key, or a key holding another type, returns the default you give. `JsonFileSettings` stores them in a small JSON file (by default `%APPDATA%\ProGriddle\settings.json`) and a missing or corrupt file just means defaults, with the next save writing a good file. `MemorySettings` is the in-memory version for tests.

### The window

`GameWindow` hosts any game, steppable, turn based or real time, and knows nothing about which one. For a steppable game it gives you a toolbar (Start or Pause, Step, Reset, the game's own commands, an optional picker, a speed slider), for a turn based game just a New game button, the game's own commands and the picker, and for a real time game a Pause button, New game, the commands and the picker. Either way it has the board, a status bar, keyboard and mouse handling, and saved window size, position and (when stepping) speed. A game describes itself to the window through `IGameInput`: Each game keeps the size and position of its own window (`<game>.window.width` and the like, so a tall board such as Space Invaders and a wide one such as Life do not fight over one shape), and a game that has none yet opens at the last window to close (`window.width` and the like). A window never opens taller or wider than the screen's working area.

| Member | Used for |
|---|---|
| `StatusText` | The status bar and window title |
| `ChoiceLabel`, `ChoiceNames`, `Choice` | An optional picker (Life's pattern list). Empty names hide it |
| `CommandNames` | Extra buttons and keys, written `Name:Letter` such as `Random:G,Clear:C` |
| `IDragInput` (implemented as well) | One method, `DragAction(x, y)`, called for each cell the pointer reaches with the left button down. The window works out the cells in between with `CellPath` (a straight line, one step along the longer side, so none is skipped) and calls it for the cell the drag started on too. A drag is not also a click. A game that does not implement it is unchanged. Life uses it to paint cells |
| `IGameOptions` (implemented as well) | Extra drop down lists: `OptionCount`, and for each option a label, a settings key, the names on offer, the current value and `SetOption`. The window builds the lists after the picker, applies a choice, redraws (an option may replace the grid, as a board size does), and saves and restores each as `<prefix>.<key>`. Life uses it for its rules and board size |
| `BannerText` | Text kept over the middle of the board while it is not empty, such as `PAUSED` or `GAME OVER`. Unlike a notice it does not fade, and the window refreshes it after every key, click and tick (`GridView:SetBanner`) |
| `HandleKey(key)`, `ReleaseKey(key)` | The game's own keys, offered before the window's, so a real time game can use the arrows and the space bar. `key` is the .NET key name (`Left`, `Space`, `Z`). Return true when the game used the key, whether or not the move was possible, so the window never gives it a second meaning. A held key arrives again and again, which is key repeat: a game that must act once per press (a turn, a hard drop) remembers the key as held and ignores its repeats until `ReleaseKey(key)`. `ReleaseKey("")` means every key is up, which the window sends when it loses the focus |
| `TakeNotice()` | A few words on what the last action did (or why it was refused), shown for a moment over the board and faded out. Returns and clears the pending notice |
| `InfoLabel`, `InfoText` | An optional text screen such as high scores, written `Name:Letter` like `Scores:H`. Empty hides it |
| `Perform(name)` | Runs one of those commands |
| `PrimaryAction(x, y)`, `SecondaryAction(x, y)`, `TertiaryAction(x, y)` | Left click, right click, and a middle click or both buttons together, on a cell |

Mouse buttons are read as a gesture and acted on when the last one is released, on the cell under the pointer, and a double click is a `PrimaryAction` followed by a `TertiaryAction`. A game can offer a text screen (`InfoLabel` and `InfoText`, which Minesweeper uses for its high scores): the window adds a button and a key and shows the text in an `InfoDialog`. The keys every steppable game gets: Space start or pause, S or Right arrow one step, R or F2 reset, + or Up faster, - or Down slower. A turn based game only answers to R and F2 (a new game), and a real time game to P or Space (pause and resume, unless the game takes the key itself through `HandleKey`) as well. `GridView` draws the board as one pixel per cell in a bitmap scaled in a single call, using a palette of hex colours where the colour of a cell is the palette entry at its value. It can also draw text in cells (`SetGlyphs`): a glyph and a colour for chosen cell values, such as the numbers, flag and bomb of Minesweeper. Give anything outside Latin 1 as a code point (`U+1F4A3`), because an ABL string cannot carry it.

### The Cookoff

The ProGriddle Cookoff (`run/run-arcade.p`) is one window with a button for every game, so a single launch command reaches them all:

```
"C:\Progress\OpenEdge\bin\prowin.exe" -T "%TEMP%\ProGriddle" -l 1024 -p tools/launch.p -param "run/run-arcade.p"
```

On Windows you can also double click `cookoff.bat` in the repository root, which does the same from any folder (it uses the install named by the `DLC` environment variable, or `C:\Progress\OpenEdge`).

Each game has a chip with its title and a colour: the one its run file asks for, or else one worked out from its title, so a game keeps its colour whatever else is added. The chips are small, two to a row, so the usual window holds ten games per tab and the list scrolls beyond that. Pointing at a chip shows that game's description under the COOKOFF badge. A click starts the game in a prowin of its own, so the Cookoff stays open and several games can be played at once. While a game is running its chip is outlined in its colour and says PLAYING in green, and goes back to normal when the game's window closes.

Nothing is registered anywhere. The Cookoff looks in the `run` folder for files named `run-*.p`, so **a new game appears as soon as its run file exists**. A run file can describe itself with one line in its header comment (and the comment must not close on that line):

```
   Arcade: Tetris | Falling blocks on a timer. Seven bag pieces, ghost piece, levels and a high score list.
```

The words before the first bar are the button's title and the words after it the line shown beside the button. An optional third part after a second bar names the colour of the chip, one of `red`, `orange`, `blue`, `purple`, `green`, `yellow` or `teal` (the first games here use the colours of the Cookoff artwork, for example `Arcade: Tetris | Falling blocks. | purple`). Without the line the title comes from the file name (`run-battleships.p` is Battleships) and there is no description. A run file that is not a game says `Arcade: hidden` (`run/run-arcade.p` does). Games are listed by title.

A second line in the same comment puts the game in a group:

```
   Category: Puzzle
```

Once any game names a category the Cookoff shows a row of tabs above the chips: one tab for each category in alphabetical order, then **Other** for games with no `Category` line, and **All** at the end. The first tab is selected when the Cookoff opens. A tab shows only the games of its group, so the window stays the same size however many games there are. With no categories at all there are no tabs. The games here use Adventure, Arcade, Puzzle, Strategy and Simulation, but a category is just a word, so use any. `tools/new-game.ps1 -Category Puzzle` writes the line for you (it defaults to Other).

It is built from the same pieces as the games: `IGameCatalog` and `DirectoryGameCatalog` (the list of games, in `Engine`), `IGameLauncher` (starts a program, with `ProcessGameLauncher` in `UI.WinForms` starting a real prowin) and `ArcadeWindow` (the window), wired together in `run/run-arcade.p`. The look comes from the Cookoff artwork and is drawn in code by `CookoffBackdrop` (the navy backdrop, the wordmark, the badge and the board of mixed games), so it stays sharp and needs no image files. Only the window icon is a file, `assets/progriddle.ico`. A game does not need to know about the Cookoff.

## Creating a new game

Time to cook up a game on the griddle. The quick way is one command, which writes a working game with its tests, run file and docs page, and gives it a button in the Cookoff:

```
powershell -NoProfile -ExecutionPolicy Bypass -File tools/new-game.ps1 -Name Pong -Title "Pong" -Blurb "A bat, a ball and the first to eleven."
```

[Adding a game](docs/adding-a-game.md) is the walk through from there, and [CONTRIBUTING.md](CONTRIBUTING.md) is how a change goes. What follows is the same game written out by hand, so you can see every piece: a complete, working game in three small files. It lights one cell and moves it along the board, so it shows every piece you need. (Run it with `prowin.exe -T "%TEMP%\ProGriddle" -l 1024 -p tools/launch.p -param "run/run-scanner.p"` once you create the files.) Replace the rules with your own.

### 1. Decide what the game is

Pick the kind (steppable, turn based or real time), the board size, the layers it needs and which store suits it. Steppable and turn based games are supported end to end today (a steppable game uses `GameController` and a clock, a turn based one `TurnController`, see [Minesweeper](docs/games/minesweeper.md) for the turn based shape). The scanner uses one layer called `state` on an `ArrayStore`.

### 2. Write the game class

Create `src/ProGriddle/Games/Scanner/ScannerGame.cls`. It inherits `AbstractGame` and implements `ISteppableGame`. Override `OnInitialise` to set up the starting board; `Initialise` has already put `Generation` back to 0.

```
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Scanner.ScannerGame INHERITS AbstractGame IMPLEMENTS ISteppableGame:

    VAR PRIVATE INTEGER mPosition.

    CONSTRUCTOR PUBLIC ScannerGame(INPUT poGrid AS Grid):
        SUPER("Scanner", poGrid).
    END CONSTRUCTOR.

    /* One lit cell moves along the board, a row at a time, and wraps round at the end. */
    METHOD PUBLIC VOID Step():
        Grid:Store:SetCellAt(1, mPosition, 0).
        mPosition = (mPosition + 1) MODULO Grid:CellCount.
        Grid:Store:SetCellAt(1, mPosition, 1).
        Generation = Generation + 1.
    END METHOD.

    METHOD PROTECTED OVERRIDE VOID OnInitialise():
        Grid:Store:FillLayer(1, 0).
        mPosition = 0.
        Grid:Store:SetCellAt(1, 0, 1).
    END METHOD.

END CLASS.
```

Set `IsOver = TRUE` when the game ends and the controller stops the clock by itself. The game never refers to a window, a timer or any .NET type.

### 3. Tell the window about the game

Create `src/ProGriddle/Games/Scanner/ScannerInput.cls` implementing `IGameInput`. This game needs no picker, no extra commands and ignores clicks, so most members are empty. A real game puts its click handling here (Life toggles a cell on a left click and places a pattern on a right click).

```
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Scanner.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Scanner.ScannerInput IMPLEMENTS IGameInput:

    VAR PRIVATE ScannerGame mGame.

    DEFINE PUBLIC PROPERTY StatusText AS CHARACTER NO-UNDO
        GET():
            RETURN SUBSTITUTE("Generation &1", mGame:Generation).
        END GET.

    DEFINE PUBLIC PROPERTY ChoiceLabel AS CHARACTER NO-UNDO
        GET():
            RETURN "".
        END GET.

    DEFINE PUBLIC PROPERTY ChoiceNames AS CHARACTER NO-UNDO
        GET():
            RETURN "".
        END GET.

    DEFINE PUBLIC PROPERTY Choice AS CHARACTER NO-UNDO
        GET():
            RETURN "".
        END GET.
        SET(INPUT pcValue AS CHARACTER):
        END SET.

    DEFINE PUBLIC PROPERTY CommandNames AS CHARACTER NO-UNDO
        GET():
            RETURN "".
        END GET.

    DEFINE PUBLIC PROPERTY BannerText AS CHARACTER NO-UNDO
        GET():
            RETURN "".
        END GET.

    DEFINE PUBLIC PROPERTY InfoLabel AS CHARACTER NO-UNDO
        GET():
            RETURN "".
        END GET.

    DEFINE PUBLIC PROPERTY InfoText AS CHARACTER NO-UNDO
        GET():
            RETURN "".
        END GET.

    CONSTRUCTOR PUBLIC ScannerInput(INPUT poGame AS ScannerGame):
        mGame = poGame.
    END CONSTRUCTOR.

    METHOD PUBLIC CHARACTER TakeNotice():
        RETURN "".
    END METHOD.

    METHOD PUBLIC LOGICAL HandleKey(INPUT pcKey AS CHARACTER):
        RETURN FALSE.
    END METHOD.

    METHOD PUBLIC VOID ReleaseKey(INPUT pcKey AS CHARACTER):
    END METHOD.

    METHOD PUBLIC VOID Perform(INPUT pcCommand AS CHARACTER):
        UNDO, THROW NEW GridException("Unknown command: " + pcCommand).
    END METHOD.

    METHOD PUBLIC VOID PrimaryAction(INPUT piX AS INTEGER, INPUT piY AS INTEGER):
    END METHOD.

    METHOD PUBLIC VOID SecondaryAction(INPUT piX AS INTEGER, INPUT piY AS INTEGER):
    END METHOD.

    METHOD PUBLIC VOID TertiaryAction(INPUT piX AS INTEGER, INPUT piY AS INTEGER):
    END METHOD.

END CLASS.
```

### 4. Write the composition root

Create `run/run-scanner.p`. This is the only place that builds concrete classes and wires them together: store, grid, game, view, clock, controller, window. Put an `Arcade: Title | one line about the game` line in its header comment and the game gets a button in [the Cookoff](#the-cookoff) with no other change. Reading board size and options from `ISettings` is the usual pattern (see `run/run-life.p`).

```
USING System.Windows.Forms.Application FROM ASSEMBLY.
USING ProGriddle.Core.*.
USING ProGriddle.Engine.*.
USING ProGriddle.Games.Scanner.*.
USING ProGriddle.UI.WinForms.*.

VAR ISettings oSettings.
VAR ScannerGame oGame.
VAR GridView oView.
VAR WinFormsClock oClock.
VAR GameController oController.
VAR GameWindow oWindow.

Application:EnableVisualStyles().
oSettings = NEW JsonFileSettings(JsonFileSettings:DefaultPath()).

/* the grid: a store with one layer called state, wrapped in a Grid */
oGame = NEW ScannerGame(NEW Grid(NEW ArrayStore(30, 20, "state"))).
oGame:Initialise().

oView = NEW GridView().
oView:SetPalette("1B1F24,F2C14E").
oClock = NEW WinFormsClock().
oController = NEW GameController(oGame, NEW WinFormsGridRenderer(oView, "state"), oClock).
oWindow = NEW GameWindow("Scanner", oController, oView, NEW ScannerInput(oGame), oClock, oSettings, "scanner").

WAIT-FOR Application:Run(oWindow).

oController:Dispose().
oClock:Dispose().
oGame:Dispose().
QUIT.
```

The palette maps cell values to colours in order: value 0 is the first colour, value 1 the second, and so on. The last argument to `GameWindow` ("scanner") is the settings prefix, so the window saves `scanner.speed` and friends.

### 5. Test it without a window

Because the game has no UI dependency, test it in plain ABLUnit under `tests/ProGriddle/Games/Scanner/`. Useful pieces already exist: `TextGridRenderer` turns a grid into text so a test can compare a whole board, `FakeClock` plus `GameController` lets a test script a session ("start, advance 750 ms, expect generation 3"), `SeededRandom` makes random boards repeatable, and `tests/ProGriddle/Games/Life/` shows the shape of a full suite (game, rules, input, a scripted session).

```
powershell -NoProfile -ExecutionPolicy Bypass -File tools/run-tests.ps1 -Filter "Scanner*"
```

### 6. Finish properly

- Run `tools/check-layering.ps1` (a game must not use the window or another game) and `tools/compile.ps1`.
- Follow the conventions in `CLAUDE.md`: wildcard `USING` per namespace, `BLOCK-LEVEL ON ERROR UNDO, THROW.` in every class, no objects created inside per-cell loops, every `MEMPTR` freed, no em dashes.
- If the game needs a change to the framework, change the framework and its tests. Do not special case a game inside `Core` or `Engine`.
- Add a page `docs/games/<game>.md` (how to play, settings, how it uses the framework, tests, performance) and add it to the [Games](#games) list below. A game is not finished until both exist.
- A window smoke test in the style of `tools/gui-smoke-life.ps1` is worth adding for any game with real interaction.

## Testing and tools

| Command | What it does |
|---|---|
| `tools/run-tests.ps1` | Runs every `tests/**/*Tests.cls` under `_progres -b`, except the WinForms ones. Exits non-zero on any failure or error |
| `tools/run-tests.ps1 -Gui` | Runs only the WinForms tests, under `prowin -b` |
| `tools/run-tests.ps1 -All` | Runs both sets |
| `tools/run-tests.ps1 -Filter "Grid*"` | Runs only test classes whose file name matches |
| `tools/run-tests.ps1 -Folder "Games/Rogue"` | Runs only the test classes whose path contains the text, such as all the tests of one game |
| `tools/check-layering.ps1` | Checks the layering rules. Needs no OpenEdge install |
| `tools/audit-conventions.ps1` | Checks the rules of `CLAUDE.md` that a script can: header comments, `BLOCK-LEVEL`, wildcard `USING`, no dashes, `MEMPTR` freed, every public member named in a test. Needs no OpenEdge |
| `tools/new-game.ps1 -Name Pong` | Starts a new game from `templates/game`: its classes, tests, run file and page. See [Adding a game](docs/adding-a-game.md) |
| `tools/check-template.ps1` | Makes a game from the template, runs its tests and removes it, to prove the template still works |
| `bench/run-life-bench.ps1` | Times the real Life engines on a 500 x 500 board for 100 generations. Takes several minutes |
| `tools/compile.ps1` | Compiles every source file in one pass and lists all errors (`-SourceOnly` skips tests) |
| `tools/gui-smoke-arcade.ps1` | Drives the Cookoff: a button for every game, starting Tetris and Life from it, the playing state and its return. Takes over the keyboard and mouse for under a minute |
| `tools/gui-smoke-life.ps1` | Drives the real Life window like a user and checks what happens. Takes over the keyboard and mouse for about a minute |
| `tools/gui-smoke-battleships.ps1` | The same for Battleships: placing a fleet, firing, marking water, a whole game, the board size picker. Takes over the keyboard and mouse for a couple of minutes |
| `tools/gui-smoke-minesweeper.ps1` | The same for Minesweeper: flags, chords, a whole game, the level picker, saved settings. Takes over the keyboard and mouse for a couple of minutes |
| `tools/take-screenshots.ps1` | Plays each game for a moment and saves a picture of its window to `assets/screenshots` for this README and the game pages (`-Only tetris,snake` takes some). Takes over the keyboard and mouse for about three minutes |
| `tools/gui-smoke-tetris.ps1` | The same for Tetris: moving, turning, held key repeat, drops and score, gravity, pause, ghost, a game over, the start level picker, saved settings. Takes over the keyboard and mouse for a couple of minutes |
| `tools/gui-smoke-2048.ps1` | The same for 2048: the arrow keys and W A S D, the score, a game played to GAME OVER, a new game, the best score saved and read back. Takes over the keyboard and mouse for a minute or two |
| `tools/gui-smoke-snake.ps1` | The same for Snake: steering, pause, the snake crashing into the wall, a new game, the best score saved and read back. Takes over the keyboard for a minute or two |
| `tools/gui-smoke-spaceinvaders.ps1` | The same for Space Invaders: the title, the wave and its colours, held keys steering the cannon, a shot, pause, a new game, the saved window size. Takes over the keyboard for about a minute |
| `tools/gui-smoke-asteroids.ps1` | The same for Asteroids: the traced title, the rule and hints, starting a game, the ship and the rocks, a held key turning the ship, the flame under thrust, a shot, pause (the picture freezes and dims), a new game, the saved window position. Takes over the keyboard for about a minute |
| `tools/look-asteroids.ps1` | Saves a screenshot of the Asteroids title screen to `build/screenshots`, sending no keys |
| `tools/gui-smoke-foreach.ps1` | The same for FOR EACH: the title, Space, the maze and its characters, Dibby eating, the arrow keys, pause, and a phantom catching him. Takes over the keyboard for about a minute and a half |
| `tools/gen-foreach-art.py` | Turns the designer's FOR EACH art (`docs/design/foreach-art.md`) into `ForEachPicture`, `ForEachArt`, `ForEachRow`, `ForEachTint` and `ForEachLook` (generated, committed). Needs Python 3 |
| `tools/gui-smoke-blastbuddies.ps1` | The same for Blast Buddies: the title, Space, the arrival by parachute, the first turn in the title bar, a held key and a shot, pause, R, the saved window size. Takes over the keyboard for about a minute |
| `tools/look-blastbuddies.ps1` | Saves a screenshot of the Blast Buddies title screen to `build/screenshots`, sending no keys |
| `tools/gen-blast-art.ps1` | Turns the designer's Blast Buddies art (`docs/design/blast-buddies-art.md`) into `BuddiesArt`, `BuddiesLook` and `TerrainThemes` (generated, committed) |
| `tools/look-spaceinvaders.ps1` | Saves a screenshot of the Space Invaders title screen to `build/screenshots`, sending no keys |
| `tools/preview-centipede.p`, `tools/preview-xevious.p`, `tools/preview-rogue.p`, `tools/preview-cuber.p`, `tools/preview-footballmanager.p` | Draw a scenario of the game (the title, play, a busy moment, a death and so on) into a BMP with no window and no keyboard, so the look can be checked from a script. Run under `_progres -b`, for example `_progres -b -p tools/preview-xevious.p -param "seed|play|file.bmp"` (Centipede takes `scenario|file.bmp`, and so does Cuber, whose scenarios are `title:300`, `ready`, `play`, `three`, `over` and `clear:30`) |
| `tools/gen-centipede-art.py` | Turns the designer's Centipede art (`docs/design/moonpatch-art.md`) into `CentipedeTint`, `CentipedeLook`, `CentipedeSprite` and `CentipedeArt` (generated, committed). Needs Python 3 |
| `tools/gen-footballmanager-art.py` | Turns the designer's Football Manager art (`docs/design/footballmanager-art.md`) into `FootballTint`, `FootballRow`, `FootballLook`, `FootballSprite` and `FootballArt` (generated, committed). Needs Python 3 |
| `tools/gen-cuber-art.py` | Turns the designer's Cuber art (`docs/design/cuber-art.md`) into `CuberTint`, `CuberRow`, `CuberLook`, `CuberSprite` and `CuberArt` (generated, committed). Needs Python 3 |
| `tools/gen-xevious-art.py` | Turns the designer's Xevious art (`docs/design/skylark-art.md`) into the `Xevious...` colour, sprite, tile and area classes (generated, committed). Needs Python 3 |
| `tools/gen-ascii-font.ps1` | Draws every ASCII character in Consolas into `AsciiFont` (8 x 14 bitmaps, generated, committed), the font of Rogue |

Results go to `build/test-results/results.xml` (plain) and `build/test-results/gui/results.xml` (WinForms). Screenshots from the smoke test go to `build/screenshots`.

Under `prowin -b` WinForms objects can be built and drawn to a bitmap, but there is no .NET message loop, so timers never tick and real input is only checked in a windowed run. Other things worth knowing about testing on OpenEdge (ABLUnit fixtures, inherited tests, exit codes) are in [OpenEdge environment notes](docs/framework/environment.md).

## More documentation

- [Adding a game](docs/adding-a-game.md): from one command to a finished game, step by step.
- [Contributing](CONTRIBUTING.md): how a change goes, the rules of the codebase and what a good pull request looks like.
- [Sound](docs/framework/sound.md): 8 bit sound effects made from recipes, how a game gets cues and sounds, the Windows player, the settings and how to add sound to a game. Tetris, Snake, Space Invaders, Asteroids, Centipede, Xevious, Cuber, Blast Buddies and FOR EACH have it.
- [OpenEdge environment notes](docs/framework/environment.md): running and testing, language gotchas, the ABL keywords to avoid.
- [Performance notes](docs/framework/performance.md): the measurements behind the storage and rendering design.
- [Accessibility](docs/accessibility.md): what works today, the known gaps, and how to keep a new game accessible.
- [Framework review](docs/framework/review.md): the Phase 7 review, what it found and fixed, and why the repository stays one piece.
- `CLAUDE.md`: the coding conventions every change follows.

## Licence

MIT, see `LICENSE`.

## Games

Start any of them from the **ProGriddle Cookoff**, one window with a button for every game below (and for any game you add, with no list to edit):

```
"C:\Progress\OpenEdge\bin\prowin.exe" -T "%TEMP%\ProGriddle" -l 1024 -p tools/launch.p -param "run/run-arcade.p"
```

[How the Cookoff finds games](#the-cookoff) and how to give yours a title and a line of description are covered above. Each game can also be started on its own with `-param "run/run-<game>.p"`, and each has its own page:

- [Conway's Game of Life](docs/games/life.md): steppable, dense and sparse engines, patterns, HighLife and other rule sets, saved settings. Playable now.
- [Battleships](docs/games/battleships.md): turn based, you against a computer on two boards, ships that may not touch, five board sizes with a fleet to match, placing by hand or at random, marking water, a hunting and targeting opponent. Playable now.
- [Minesweeper](docs/games/minesweeper.md): turn based, the classic Windows rules, four levels, a high score list and screen per level, question marks, chording (both buttons, middle or double click). Playable now.
- [Tetris](docs/games/tetris.md): real time, seven bag pieces falling on a timer, held key repeat, ghost piece, next piece panel, pause, levels and scoring, a start level picker, a high score list, and the Lantern Glass pixel look with a lock flash, drop trail, line clear wipe, level up sweep and game over animation, and soft 8 bit sound effects (M switches them). Playable now.
- [2048](docs/games/2048.md): turn based, slide and join the tiles with the arrow keys, a best score, any board size from 2 x 2. Playable now.
- [Snake](docs/games/snake.md): real time, steer with the arrow keys, eat to grow and speed up, two turns can wait for a quick corner, a best score, any board size from 5 x 5, and the Lantern Glass pixel look with a tongue, an eat wave, a crash fade and a gold win, and soft 8 bit sound effects (M switches them). Playable now.
- [Asteroids](docs/games/asteroids.md): real time on a 320 x 240 pixel canvas in direct colour, vector outlines turned to 64 headings, a ship that turns, thrusts and drifts on a screen that wraps, rocks that split, saucers, hyperspace, debris and sparks, a traced title, a designed look, adjustable speed, chiptune sound effects with looping thrust and saucer hums (M switches them). Playable now.
- [FOR EACH](docs/games/foreach.md): a maze game for people who know what the name means: real time on a 224 x 288 pixel canvas, Dibby the database drum eats every bit of data in a dark data centre while four phantoms (Mary, Rich, Brian and Chip, each hunting in its own way) chase him, commit tokens roll them back, bonus items, cartoons between levels, the "Night Shift" look drawn from the designer's file by a generator, and chiptune sound with an alarm that speeds up (M switches it). Playable now.
- [Blast Buddies](docs/games/blast-buddies.md): turn based artillery on a 384 x 240 pixel canvas of destructible ground coloured by one rule from the depth of each pixel, two to four teams of three or four buddies, wind, a charged bazooka shot, holes, scorch and the crumb rule, drowning, fall damage, gravestones, a computer player (Easy, Normal, Hard) that tries shots in slices, three themes, a title screen with a rocket that bites the title, the explosion recipe with a shake, and sound (M switches it). Playable now with the bazooka; the other weapons are planned.
- [Space Invaders](docs/games/spaceinvaders.md): real time on the arcade's 224 x 256 grid in direct colour, one shot at a time, one invader moved a frame so the rack speeds up as it dies, crumbling shields, three bombs, the mystery saucer, a neon look, adjustable speed, the arcade's four note march and other sound effects (M switches them). Playable now.
- [Centipede](docs/games/centipede.md): real time on a 240 x 256 pixel canvas in direct colour, a fixed shooter by moonlight in an original look (the six nights of "Moonlit Bed"): a crawler that drops a row and turns at every obstacle, shooting a segment leaves a new obstacle and splits the train, three pests (the dropper, the zigzagger paying 900 close and 300 far, and the poisoner that makes the crawler dive), loose heads from wave 2, an extra shooter every 12000, adjustable speed, a best score, and 8 bit sound with looping hums for the spider and the scorpion. Playable now.
- [Xevious](docs/games/xevious.md): real time on a 224 x 288 pixel canvas in direct colour, a vertical scroller in the designer's "First Light" look: the Zapper for the air, the Blaster for the ground (a bomb that lands on a sight), eight air enemies in waves (one that cannot be killed), seven ground targets on pads, hidden towers and pennants, 16 stages of generated land (rivers, roads, bridges, forests that join by corners, land lines) with a Citadel at the end of every fourth, a bonus for the ground destroyed, shadows, haze and the light of bursts, adjustable speed, a best score, and 8 bit sound. Playable now.
- [Rogue](docs/games/rogue.md): turn based, an ASCII dungeon crawler after the 1980 original on a screen of 80 x 24 characters of an 8 x 14 pixel font: 26 levels of rooms (some dark) and corridors (some secret), the Amulet of Yendor on the last, 26 monsters A to Z with their specials, potions, scrolls, wands and rings with colours, titles, metals and stones that change every game until you find out what they are, cursed things, traps, hunger, running, throwing, and the ten best games kept. Movement by vi keys or the number pad (a button switches them). Playable now.
- [Draughts](docs/games/draughts.md): turn based, English draughts on an 8 x 8 board with compulsory and multiple jumps and kings, against a computer that learns you: it plays at a level (a search whose depth and mistakes follow the level) that moves after every game towards the point where you win half your games, and keeps a profile of your style (six traits, habitual openings, your record and the level game by game) on a screen of its own, all in the settings file. Takeback, Black or White. Built and tested headless; the window has not been run yet.
- [Football Manager](docs/games/footballmanager.md): a management game after the rules of the 1982 original, on a 320 x 240 pixel canvas in the designer's "Chalk and Floodlights" look: take a club up from the fourth division, picking the team each week against opposition numbers, watching the match as highlights (a slanted floodlit pitch, seven figures, a goal mouth close up) and minding gate money, wages, rent, a bank loan and the transfer market, over 15 league matches and the F.A. Cup a season. Keyboard only. Playable, but the window has not been run, only the headless preview.
- [Cuber](docs/games/cuber.md): real time on a 256 x 256 pixel canvas in direct colour, a hopping puzzle in the designer's "Dusk Lamps" look: Pip hops down a pyramid of 28 lamps along four diagonals and lights each one (a ring first on later levels), while a seed hatches into a Coil that hunts it, Thorns and a freezing Frost bounce down, two moths put lamps out, and halos at the sides lift it home and drop the Coil off the edge. Four lights, four rounds to a level, the rules and the speed change with the level. Soft glassy sound (M switches it). Playable now.
- [Dominion](docs/games/dominion.md): a deck building card game against one to three computer players on an 800 x 480 pixel canvas in the designer's "Woodcut and Walnut" look: mouse driven, with a card at full size under the pointer, all 24 kingdom cards plus the Rising Sun variant (25 more cards, Events and Prophecies), animations, opponents that can adapt to how well you play, and 16 bit sound effects.
