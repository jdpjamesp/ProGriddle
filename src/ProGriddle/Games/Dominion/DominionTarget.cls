/* What the pointer is over on the table: nothing, a card of the hand, a pile of the supply, a plate of a player, a button, the trash, a card in play, the deck or the discard pile of the viewed player, or the Prophecy; and on the setup screen a chip for the number of opponents, a level, a pace, how much to animate, whether to adapt, which variant or which kingdom, or the box of the human's name. */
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
                KingdomChip
                NameBox
                VariantChip
                Prophecy
                DetailsTab
                DiscardChoice
                Event.

END ENUM.
