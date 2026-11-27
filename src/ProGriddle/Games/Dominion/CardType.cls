/* The main type of a card, which decides its frame: a treasure (money), a victory card (points), a curse (minus points) or an action card (a kingdom card). Whether an action is also an attack or a reaction is asked of CardInfo separately. */
ENUM ProGriddle.Games.Dominion.CardType:

    DEFINE ENUM TreasureCard = 0
                VictoryCard
                CurseCard
                ActionCard.

END ENUM.
