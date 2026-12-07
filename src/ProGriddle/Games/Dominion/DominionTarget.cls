/* What the pointer is over on the table: nothing, a card of the hand, a pile of the supply, a plate of a player, a button, the trash, a card in play, or the deck or the discard pile of the viewed player; and on the setup screen a chip for the number of opponents, a level, a pace, how much to animate, whether to adapt or which kingdom. */
ENUM ProGriddle.Games.Dominion.DominionTarget:

    DEFINE ENUM Nothing = 0
                HandCard
                SupplyPile
                Plate
                Button
                Trash
                InPlayCard
                DeckPile
                DiscardPile
                OpponentChip
                LevelChip
                PaceChip
                AnimationChip
                AdaptChip
                KingdomChip.

END ENUM.
