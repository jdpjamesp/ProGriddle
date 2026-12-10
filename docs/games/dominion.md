# Dominion

![Dominion: your turn, with a Village and a Smithy in play](../../assets/screenshots/dominion.png)

A deck building card game for you and one to three computer players, on an 800 x 480 pixel canvas in the designer's "Woodcut and Walnut" look (`docs/design/dominion-art.md`). Everyone starts with the same ten weak cards and buys better ones from a shared supply. When the game ends, whoever owns the most victory points wins. The card names are the published game's for now and are to be renamed before any publishing; the art is original.

## Playing it

From the repository root, or from the Cookoff (`cookoff.bat`), under Strategy:

```
"C:\Progress\OpenEdge\bin\prowin.exe" -T "%TEMP%\ProGriddle" -l 4096 -p tools/launch.p -param "run/run-dominion.p"
```

Optional entries after the program name: a settings file (`default` for `%APPDATA%\ProGriddle\settings.json`), a number of seconds after which the window closes by itself, and a seed for the game (the last two are for scripted checks). The window takes a few seconds to appear while the card pictures are made.

## Rising Sun

The setup screen has a **Variant** switch: Classic is the game described here, Rising Sun adds the expansion. Each variant remembers the kingdom last chosen for it. It has Debt, Shadow, Duration and Command cards, Events, Omens and all fifteen Prophecies, and twenty-five kingdom cards of its own: Litter, Root Cellar, Imperial Envoy, Craftsman, Gold Mine, Change, Artist, Rice, Rice Broker, Aristocrat, Alley, Fishmonger, Ninja, Ronin, Tanuki, Snake Witch, Tea House, Rustic Village, Poet, River Shrine, Mountain Shrine, Kitsune, Samurai, Riverboat and Daimyo. Four more basic game cards, Artisan, Harbinger, Merchant and Poacher, are there for the rulebook's kingdoms. The art is the designer's own (section 14 of `docs/design/dominion-art.md`).

| Kingdom | What it comes with |
|---|---|
| Heading East | the Progress Prophecy |
| Dawn of an Era | the Kind Emperor Prophecy and the Practice Event |
| Spring Forward | the Rapid Expansion Prophecy, and Market on the Riverboat |
| Money to Burn | the Panic Prophecy and the Gather Event |
| Random (the default) | ten Rising Sun cards and two Events |
| Mixed | ten from Rising Sun and the classic cards together, and two Events |

**Debt**: some cards give you Debt, and a card may cost Debt instead of coins (Artist costs 8 Debt, so it can be bought with no coins at all). While you owe any Debt you cannot buy. Pay it off at any point in your turn, one coin each, with the PAY DEBT button or B. A card that gains "a card costing up to" some number can never gain one that costs Debt. What each player owes is shown as a red token on their plate.

**Shadow cards** (Alley, Fishmonger, Ninja, Ronin, Tanuki) go to the bottom of your deck whenever it is shuffled, and can be played from anywhere in your deck as though they were in your hand. Yours are shown to the right of your hand, framed and marked IN DECK; click one to play it. They are not in your hand, so they cannot be discarded or trashed from there. A Throne Room can play one.

**Duration and Command cards**: a Duration card stays in play while it still has something to do, ringed in the IN PLAY panel once it is from an earlier turn. A Samurai stays for the rest of the game and gives +1 Coin at the start of each of your turns. A Riverboat plays a card set aside at the start of the game (named in the IN PLAY panel, and shown last on the CARDS IN SUPPLY screen) at the start of your next turn. A Daimyo makes your next Action that is not a Command play a second time. A Throne Room or Daimyo that plays a Duration card again stays in play with it.

**Omens and the Prophecy**: a kingdom with an Omen card (Tea House, Rustic Village, Poet, River Shrine, Mountain Shrine, Kitsune) is dealt one Prophecy, with 5, 8 or 10 Sun tokens on it for 2, 3 or 4 players. Each time an Omen is played, one Sun comes off before the card does anything else. The Prophecy does nothing until the last Sun has gone, and from then on it applies to everybody for the rest of the game. It is shown above the log, dim while it waits and bright once it is in force.

| Prophecy | Once in force |
|---|---|
| Approaching Army | +1 Coin after you play an Attack. An eleventh kingdom pile, an Attack, is dealt at the start |
| Biding Time | your hand is set aside at Clean-up and comes back at the start of your next turn |
| Bureaucracy | gaining a card that does not cost 0 also gains a Copper |
| Good Harvest | the first time you play each differently named Treasure in a turn, first +1 Buy and +1 Coin |
| Great Leader | +1 Action after each Action card you play |
| Kind Emperor | at the start of your turn, and when the last Sun goes, gain an Action into your hand |
| Progress | cards you gain go onto your deck |
| Rapid Expansion | an Action or Treasure you gain is set aside and played at the start of your next turn |
| Sickness | at the start of your turn, gain a Curse onto your deck or discard 3 cards |
| Divine Wind | when the last Sun goes, every kingdom pile is taken away and ten new ones are dealt |
| Enlightenment | Treasures are Actions too; played in your Action phase one gives +1 Card and +1 Action instead of its coins |
| Flourishing Trade | cards cost 1 less, and unused Action plays can be used as Buys |
| Growth | when you gain a Treasure, you gain a cheaper card |
| Harsh Winter | when you gain a card on your turn, you take the Debt lying on its pile, or else leave 2 Debt there |
| Panic | a Treasure gives +2 Buys when played, and goes back to its pile when it leaves play |

**Events**: a Rising Sun game may have one or two Events beside the Prophecy. An Event is bought in your Buy phase with a buy and its cost, and does its work at once; it is not a card you keep. After buying one you can play no more Treasures that turn.

| Event | Cost | What it does |
|---|---|---|
| Amass | 2 | if you have no Actions in play, gain an Action costing up to 5 |
| Asceticism | 2 | pay any number of coins to trash that many cards from your hand |
| Continue | 8 Debt | once a turn: gain a non-Attack Action costing up to 4, go back to your Action phase and play it, +1 Action and +1 Buy |
| Credit | 2 | gain an Action or Treasure costing up to 8 and take Debt equal to its cost |
| Foresight | 2 | reveal cards until an Action; it is set aside and comes into your hand at the end of the turn |
| Gather | 7 | gain a card costing exactly 3, one costing exactly 4 and one costing exactly 5 |
| Kintsugi | 3 | trash a card from your hand; if you have gained a Gold this game, gain a card costing up to 2 more |
| Practice | 3 | you may play an Action from your hand twice |
| Receive Tribute | 5 | if you gained 3 cards this turn, gain up to 3 differently named Actions you have none of in play |
| Sea Trade | 4 | +1 Card for each Action you have in play, then trash up to that many cards |


## Your name and your choices

Click your row on the setup screen to type your name, then press Return (Escape keeps the old one, and a click elsewhere keeps what you typed). A name has up to 12 letters, digits, spaces and hyphens; the first letter of each word is a capital, and Shift gives a capital anywhere else. The opponents' names are not allowed, and an empty name goes back to "You".

Your name and everything chosen on the setup screen (opponents and their levels, kingdom, including the ten last drawn at random, pace, animation and Adapt to me) are kept in the settings for next time.

## A turn

1. **Action**: you have one action. Click a lit action card to play it. Some cards give more actions.
2. **Buy**: play your treasures (click them, or press T for all of them), then click a lit pile to buy the card. You have one buy.
3. **Cleanup**: everything goes to your discard pile and you draw five new cards. When the deck runs out the discard pile is shuffled into a new one.

The game ends after a turn in which the last Province was taken or a third supply pile ran out. Level scores go to the player with fewer turns.

## Controls

| Mouse | |
|---|---|
| click a card in your hand | play it, or pick it when a card asks |
| click a supply pile | buy it, or gain it when a card asks |
| click an Event | buy it (Rising Sun) |
| rest on a card, or right click | see it at full size, always in the same place at the right, below the buttons |
| click a player's plate | see their cards |
| click the trash or a discard pile | see what is in it |

| Key | |
|---|---|
| Space or Return | start, end the phase, confirm |
| E | end the phase |
| T | play all treasures |
| B | pay off Debt (Rising Sun) |
| D | cards in supply |
| H | help |
| P | pause |
| Escape | take back picks, pause, or go back |
| 1, 2 | answer a question with two answers |
| 1 to 4 | choose from a Kitsune's four, then Space or Return |
| M | sound on or off |

The window's own New game button (R or F2) deals again with the same players.

## The cards

Seven basic cards (Copper, Silver, Gold, Estate, Duchy, Province, Curse) and ten kingdom cards a game, from 24. The setup screen chooses the ten:

| Choice | The ten cards |
|---|---|
| First game | Cellar, Moat, Village, Woodcutter, Workshop, Militia, Remodel, Smithy, Market, Mine |
| Market day | Chapel, Village, Feast, Moneylender, Throne Room, Council Room, Laboratory, Market, Mine, Adventurer |
| Hard times | Chapel, Moat, Village, Bureaucrat, Militia, Spy, Thief, Gardens, Library, Witch |
| Random | ten of the 24, with a Shuffle button for another ten |

What every card does is in `docs/design/dominion-rules.md`, and in the game on the CARDS IN SUPPLY screen (D). The computer pace (slow, normal, fast, instant) is also chosen on the setup screen.

## Questions and attacks

When a Spy or a Thief turns up a card, the question says in large letters whose it is. A question that follows one you have just answered takes no answer for a moment, so a double click cannot answer it unseen. When another player shows a Moat, a notice says so for a few seconds; they are then skipped, which is why a Spy may show you only your own card.

## The window

Dominion always runs full screen (maximised, without the toolbar and status bar; close or minimise it from the title bar). The picture is 800 x 480 drawn at a whole multiple, 2x on a 1920 x 1080 screen, and the program tells Windows not to stretch it on a scaled display, so the lettering stays sharp.

## The opponents

Dominique (Easy), Valdomiro (Medium) and Radomir (Hard) all know the same game: money first, a Witch, Laboratory or Market where there is one, a Militia or a Smithy or two in proportion to the deck, victory cards at the right time, and never ending the game while behind. They differ in how often they slip and buy something else. Their strength is a number from 0 to 100: 25 for Easy, 55 for Medium and 90 for Hard.

**Adapt to me** (a switch on the setup screen, off at first) sets their strength from your rating instead. Dominique plays 12 below it (Gentle), Valdomiro at it (Even) and Radomir 12 above it (Stretch). Your rating starts at 40 and is updated after every game you finish, whether adapting or not: beating a strong opponent raises it more than beating a weak one, in big steps at first and small ones later. A game you leave early does not count. It is kept in the settings.

The strengths are measured with `tools/brain-arena.p` (two players): each step of 20 wins 73 to 82 games in 100 against the step below, in the first ten cards, Market day, Hard times and random kingdoms alike, and 100 wins about 82 against plain Big Money.

A strong opponent takes one Chapel in its first turns when there is no Militia or Smithy to open with, and thins its deck without leaving itself short of money. Late in a game a deck of 20 cards or more makes it buy Gardens. It does not seek out Throne Rooms: no rule for buying them beat leaving them alone. When it has one, it doubles the card that does most when played twice.

## The opponents in Rising Sun

They buy Events (all but Continue, whose 8 Debt costs more than it brings), count Flourishing Trade's lower prices and Great Leader's free actions, and take the better Action when a card or Prophecy gives one away. They do not take Debt they could not pay off, which under Panic means none at all, and in a game that has run past 40 turns they buy to run the piles out. Against the same opponent that ignores Events and Prophecies they win about 56 games in 100 with two Events on the table.

## Animations

Cards slide into play, fly from the deck to your hand, and from the supply to a discard pile with a sparkle. A shuffle riffles, a trashed card crumbles, an emptied pile flashes, a refused click shakes, a Curse arrives in a grey puff, the counters roll to their new numbers, the hand closes up after a card leaves it, the card under the pointer comes in over two frames, and a banner says whose turn it is. When you end your turn your new hand is dealt before the view moves on. The title deals its cards and then a glint crosses its name every few seconds, and the winner gets confetti. The setup screen has Full, Short (twice as fast) and Off.

In Rising Sun a Sun lifts off the Prophecy and flies to whoever took it; the last one brings a banner, THE SUN HAS RISEN; Debt drops onto the counter and coins fly into it when it is paid; a Shadow card leaps up out of the deck; a bought Event is punched and a ghost of it rises; and the Divine Wind sweeps the old kingdom away before the new piles are dealt.

## Sound

Effects only, with no background music: cards played, drawn, discarded, shuffled and torn up, coins for treasures and a buy, drums for an attack, a clang for a Moat, a sour pair of notes for a curse, a bell for an empty pile and for your turn, knocks for a refused click, and a short flourish for winning or losing. They are timed to the animations, and the computers' draws and shuffles are left out unless you are looking at them. The SOUND button on the table (under HELP AND RULES), the one in the pause menu, or M switches sound off, and `sound.on` and `sound.volume` are shared with the other games.

The sounds are 16 bit, 44.1 kHz WAV files in `src/ProGriddle/Games/Dominion/Sounds`, made by `python tools/gen-dominion-sounds.py`: change the script and run it. `DominionCue` names them, `DominionCues` says when they play and `DominionSounds` loads them.

Rising Sun has a set of its own in `Sounds/Rising`, of koto, taiko, wooden clappers, temple bells, singing bowls and flute, with extra sounds for a Sun, the Prophecy waking, Debt, Events, the Divine Wind and Shadow cards.

## Not built yet

- The computer players are money players with a few good actions: they do not build chains of actions around a Throne Room or Village, or rush Gardens with Workshops.

## How it is put together

| Class | What it does |
|---|---|
| `DominionGame`, `DominionWorld`, `Turn` | the rules, with no screen; the game is an `IRealTimeGame` whose clock paces the computers |
| `DominionUi`, `DominionChoices` | what the screen remembers, and the setup of the next game |
| `DominionPainter` | draws a screen only when something it shows has changed |
| `SkilledBrain`, `DominionRating` | a computer player with a strength, and your rating |
| `DominionEvents`, `DominionEffects`, `RisingAnimations` | the rules record what happened, and the effects turn that into timed moves on the game's clock |
| `EventEffect`, `Prophecies`, `RisingSense` | what the Events and Prophecies do, and what the computer players make of the Events |
| `DominionTable`, `DominionDialogs`, `DominionFrontScreens`, `DominionInfoScreens` | the screens |
| `DominionInput`, `DominionHits` | the mouse and keys |
| `DominionLayout`, `DominionPages`, `DominionAsk` | where things are, shared by drawing and clicking |

The art classes are generated by `python tools/gen-dominion-art.py` from the design file: change the design and run the script, never edit them. `tools/preview-dominion-table.p` paints any screen into a BMP with no window.
