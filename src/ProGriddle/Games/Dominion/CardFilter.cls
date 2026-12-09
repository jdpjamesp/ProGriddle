/* Which cards a question lets the player pick, from the hand or from the supply. */
ENUM ProGriddle.Games.Dominion.CardFilter:

    DEFINE ENUM AnyCard = 0
                TreasureCards
                ActionCards
                VictoryCards
                CopperCards
                PeacefulActions
                ActionOrTreasure.

END ENUM.
