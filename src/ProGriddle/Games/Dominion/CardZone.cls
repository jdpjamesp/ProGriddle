/* A pile of cards in order: a deck, a hand, a discard pile, the cards played, the trash. Position 1 is the bottom, the last position is the top (the card drawn next from a deck). Holds up to 300 cards, and throws GridException for a position that is not there. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.CardZone FINAL:

    VAR PRIVATE INTEGER[300] mCard.

    /* How many cards are in the zone. */
    DEFINE PUBLIC PROPERTY Total AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    /* The card at position piPosition (1 to Total). */
    METHOD PUBLIC INTEGER CardAt(INPUT piPosition AS INTEGER):
        IF piPosition < 1 OR piPosition > Total THEN
            UNDO, THROW NEW GridException("No card at position " + STRING(piPosition) + " of " + STRING(Total)).
        RETURN mCard[piPosition].
    END METHOD.

    /* Puts a card on the top. */
    METHOD PUBLIC VOID AddCard(INPUT piCard AS INTEGER):
        IF Total >= EXTENT(mCard) THEN UNDO, THROW NEW GridException("A pile of cards cannot hold more than 300").
        Total = Total + 1.
        mCard[Total] = piCard.
    END METHOD.

    /* Takes the top card off and returns it. */
    METHOD PUBLIC INTEGER TakeTop():
        RETURN TakeAt(Total).
    END METHOD.

    /* Takes the card at a position out (the cards above it move down) and returns it. */
    METHOD PUBLIC INTEGER TakeAt(INPUT piPosition AS INTEGER):
        VAR INTEGER i.
        VAR INTEGER card.
        card = CardAt(piPosition).
        DO i = piPosition TO Total - 1:
            mCard[i] = mCard[i + 1].
        END.
        Total = Total - 1.
        RETURN card.
    END METHOD.

    /* The lowest position of a card, or 0 when it is not here. */
    METHOD PUBLIC INTEGER FindCard(INPUT piCard AS INTEGER):
        VAR INTEGER i.
        DO i = 1 TO Total:
            IF mCard[i] = piCard THEN RETURN i.
        END.
        RETURN 0.
    END METHOD.

    /* How many of one card are here. */
    METHOD PUBLIC INTEGER CountOf(INPUT piCard AS INTEGER):
        VAR INTEGER i.
        VAR INTEGER found.
        DO i = 1 TO Total:
            IF mCard[i] = piCard THEN found = found + 1.
        END.
        RETURN found.
    END METHOD.

    /* Puts every card on the top of another zone, in order, and leaves this one empty. */
    METHOD PUBLIC VOID MoveAllTo(INPUT poOther AS CardZone):
        VAR INTEGER i.
        DO i = 1 TO Total:
            poOther:AddCard(mCard[i]).
        END.
        Total = 0.
    END METHOD.

    /* Moves the card at a position to the bottom (the cards under it move up). */
    METHOD PUBLIC VOID Sink(INPUT piPosition AS INTEGER):
        VAR INTEGER i.
        VAR INTEGER card = CardAt(piPosition).
        DO i = piPosition TO 2 BY -1:
            mCard[i] = mCard[i - 1].
        END.
        mCard[1] = card.
    END METHOD.

    /* Takes every card out. */
    METHOD PUBLIC VOID RemoveAll():
        Total = 0.
    END METHOD.

    /* Puts the cards in a new random order, using the random source given. */
    METHOD PUBLIC VOID ShuffleWith(INPUT poDice AS IRandom):
        VAR INTEGER i.
        VAR INTEGER j.
        VAR INTEGER held.
        DO i = Total TO 2 BY -1:
            j = poDice:NextInt(i) + 1.
            held = mCard[i].
            mCard[i] = mCard[j].
            mCard[j] = held.
        END.
    END METHOD.

END CLASS.
