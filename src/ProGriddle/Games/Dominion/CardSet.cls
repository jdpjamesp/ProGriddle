/* Which box a card comes from: the seven cards every game has, the kingdom cards of the first game, those of Rising Sun, or the four cards of the base game that the Rising Sun kingdoms use. */
ENUM ProGriddle.Games.Dominion.CardSet:

    DEFINE ENUM BasicSet = 0
                ClassicSet
                RisingSunSet
                BaseExtraSet.

END ENUM.
