# Dominion: the rules as built

The rules the code follows, written from the published game as understood, in our own words. Card names are the original's for now (see `dominion-plan.md`). The numbers live in `DominionRules`, the card facts in `CardInfo`, the turn in `Turn`.

## Players and setup

- 2 to 4 players in seats 1 to 4. Seats with no brain are played by a person (`DominionGame:IsHuman`).
- **Supply, 17 piles in this order:** Copper, Silver, Gold, Estate, Duchy, Province, Curse, then the 10 kingdom piles cheapest first (ties in card order).
  - Copper: 60 less 7 for each player (46, 39, 32). Silver 40. Gold 30.
  - Estate, Duchy, Province and Gardens: 8 for 2 players, 12 for 3 or 4.
  - Curse: 10 for each player after the first (10, 20, 30).
  - Each other kingdom card: 10.
- **Starting deck:** 7 Copper and 3 Estate (taken from outside the supply), shuffled, then a hand of 5.
- **Kingdom:** 10 different kingdom cards of the 24, given as a list of names or picked at random. The setup screen offers three fixed sets and a random one (`DominionChoices:ChooseKingdom`).
- The first player is picked at random.

## A turn

A turn has an action phase and a buy phase, then an automatic cleanup. The player starts with **1 action, 1 buy and 0 coins**.

1. **Action phase.** The player may play one action card from the hand for each action they have. Playing one costs an action, moves the card to the played cards, and does what it says (cards can give more actions, cards, buys and coins). The phase ends when the player says so, when no action is left, when the hand has no action card, or when the player plays a treasure or buys a card (the game moves on by itself in the first three cases).
2. **Buy phase.** The player may play treasures from the hand (each adds its coins; `PlayAllTreasures` plays them all) and then buy cards: one buy and the card's cost in coins each. A bought card goes to the discard pile, and nothing can be bought from an empty pile.
3. **Cleanup.** The hand and every played card go to the discard pile, the player draws 5 cards, and play passes to the next seat. When the deck runs out while drawing, the discard pile is shuffled into a new deck, and when both are empty the drawing just stops.

## End of the game

The game ends at the end of a turn (after the cleanup) when the **Province pile is empty** or **three supply piles are empty**.

## Scoring

Every card a player owns counts: Estate 1, Duchy 3, Province 6, Curse minus 1, and each Gardens 1 for every 10 cards the player owns (rounded down). The highest score wins. A tie goes to the player who took **fewer turns**, and players still level share the win (`Scoring:RankOf` gives 1 to each of them).

## Questions

Some cards stop the game and ask a player something. Nothing else can happen until it is answered (`Turn:Choose`). There are three kinds of question: pick cards from the hand (a comma list of hand positions), pick a pile to gain from (a card number), and pick an option (1 or 2). A card may narrow which cards or piles will do (`CardFilter`) and show cards to the one answering. A bad answer is refused and the question stays.

## The kingdom cards

| Card | Cost | Types | What it does |
|---|---|---|---|
| Cellar | 2 | Action | +1 Action. Discard any number of cards (none is allowed), then draw that many. |
| Moat | 2 | Action, Reaction | +2 Cards. When attacked, you may show this from your hand to be safe. |
| Village | 3 | Action | +1 Card, +2 Actions. |
| Woodcutter | 3 | Action | +1 Buy, +2 Coins. |
| Workshop | 3 | Action | Gain a card costing up to 4 coins. |
| Smithy | 4 | Action | +3 Cards. |
| Militia | 4 | Action, Attack | +2 Coins. Each other player discards down to 3 cards in hand. |
| Remodel | 4 | Action | Trash a card from your hand. Gain a card costing up to 2 more than it. |
| Market | 5 | Action | +1 Card, +1 Action, +1 Buy, +1 Coin. |
| Council Room | 5 | Action | +4 Cards, +1 Buy. Each other player draws a card. |
| Chapel | 2 | Action | Trash up to 4 cards from your hand. |
| Bureaucrat | 4 | Action, Attack | Gain a Silver onto your deck. Each other player puts a Victory card from hand onto their deck, or shows they have none. |
| Feast | 4 | Action | Trash this card. Gain a card costing up to 5. |
| Gardens | 4 | Victory | Worth 1 point for every 10 cards you own, rounded down. |
| Moneylender | 4 | Action | You may trash a Copper from your hand for +3 Coins. |
| Spy | 4 | Action, Attack | +1 Card, +1 Action. Each player, you first, shows their top card and you choose: discard it or put it back. |
| Thief | 4 | Action, Attack | Each other player reveals their top 2 cards. If any are Treasures one is trashed, your choice, and you may keep it. The rest are discarded. |
| Throne Room | 4 | Action | You may play an Action card from your hand twice. |
| Festival | 5 | Action | +2 Actions, +1 Buy, +2 Coins. |
| Laboratory | 5 | Action | +2 Cards, +1 Action. |
| Library | 5 | Action | Draw until you have 7 cards in hand. You may set aside Actions as you draw them; they are discarded afterwards. |
| Mine | 5 | Action | You may trash a Treasure from your hand and gain a Treasure costing up to 3 more, into your hand. |
| Witch | 5 | Action, Attack | +2 Cards. Each other player gains a Curse. |
| Adventurer | 6 | Action | Reveal cards from your deck until you find 2 Treasures. Take them; discard the others. |

How the code treats them:

- **Attacks** go through the other players in turn order after the attacker (`AttackFlow`). A player holding a **Moat** is always asked whether to reveal it (option 1 yes, option 2 no). A player who reveals is skipped. The Militia question is asked only of a player with more than 3 cards, and the answer must discard exactly the excess.
- **Throne Room** plays the card once at once and keeps the second play (`DominionWorld:Replays`) until the first has finished its questions and attacks. On another Throne Room it gives two different cards twice each. A Feast played twice is trashed once and gains twice.
- **Gaining** a card (Workshop, Remodel, Feast) goes to the discard pile. A gain is not asked at all when no pile has a card cheap enough.
- **Remodel** with an empty hand asks nothing. Its second question comes only after the trash.
- **Cellar** with no other card in hand asks nothing.

## The computer players

Each computer seat has an `IBrain`. `DominionGame:Step` makes one move for it (play an action, play the treasures, buy a card, answer a question, or end the turn), so a screen can pause between moves.

- **BigMoneyBrain** buys by coins: 8 or more with a Gold already owned a Province, 6 or 7 a Gold (a Duchy when 3 or fewer Provinces are left), 5 a Silver (a Duchy when 5 or fewer are left), 3 or 4 a Silver (an Estate when 2 or fewer are left), 2 an Estate only when 3 or fewer are left. Given a list of action cards it buys one of each with 3 to 5 coins until only 4 Provinces are left. It plays actions that give more actions first. It always reveals a Moat, gains the best card it can (Province, Gold, Silver, Copper, Estate), and gives up its worst cards first (Curse, victory cards, Copper, then the rest).

## Not yet built

Sound and saving.
