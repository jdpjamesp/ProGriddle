/* Which cards the pile viewer shows: the trash, a player's discard pile, or every card a player owns (the decks at the end of a game). */
ENUM ProGriddle.Games.Dominion.DominionViewing:

    DEFINE ENUM Trash = 0
                Discard
                Owned.

END ENUM.
