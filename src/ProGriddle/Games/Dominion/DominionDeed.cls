/* A thing that happened to the cards, as the rules record it for the screen to show: a turn began, a card was drawn, played, gained or trashed, a discard pile was shuffled into a deck, a supply pile ran out, cards were discarded, one was bought (recorded after it is gained) or a Moat was shown. Rising Sun adds: a Sun was taken, the Prophecy woke, Debt was taken or paid off, an Event was bought and the Divine Wind changed the kingdom. */
ENUM ProGriddle.Games.Dominion.DominionDeed:

    DEFINE ENUM TurnBegan = 1
                Drew
                Played
                Gained
                Trashed
                Shuffled
                PileRanOut
                Discarded
                Bought
                Blocked
                SunTaken
                ProphecyWoke
                DebtTaken
                DebtPaid
                EventBought
                KingdomSwept.

END ENUM.
