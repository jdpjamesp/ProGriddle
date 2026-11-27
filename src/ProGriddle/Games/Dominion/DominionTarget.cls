/* What the pointer is over on the table: nothing, a card of the hand, a pile of the supply, a plate of a player, a button, the trash, a card in play, or the deck or the discard pile of the viewed player. */
ENUM ProGriddle.Games.Dominion.DominionTarget:

    DEFINE ENUM Nothing = 0
                HandCard
                SupplyPile
                Plate
                Button
                Trash
                InPlayCard
                DeckPile
                DiscardPile.

END ENUM.
