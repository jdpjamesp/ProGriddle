/* A thing that happened to the cards, as the rules record it for the screen to show: a turn began, a card was drawn, played, gained or trashed, a discard pile was shuffled into a deck, or a supply pile ran out. */
ENUM ProGriddle.Games.Dominion.DominionDeed:

    DEFINE ENUM TurnBegan = 1
                Drew
                Played
                Gained
                Trashed
                Shuffled
                PileRanOut.

END ENUM.
