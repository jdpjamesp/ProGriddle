/* One player's cards and name: the deck, the hand, the discard pile and the cards played this turn, and Turns counts the turns taken, for the tie break at the end. */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionPlayer FINAL:

    DEFINE PUBLIC PROPERTY PlayerName AS CHARACTER NO-UNDO
        GET.
        PRIVATE SET.

    DEFINE PUBLIC PROPERTY Deck AS CardZone NO-UNDO
        GET.
        PRIVATE SET.

    DEFINE PUBLIC PROPERTY Hand AS CardZone NO-UNDO
        GET.
        PRIVATE SET.

    DEFINE PUBLIC PROPERTY Discard AS CardZone NO-UNDO
        GET.
        PRIVATE SET.

    /* The action and treasure cards played in the turn so far. */
    DEFINE PUBLIC PROPERTY Played AS CardZone NO-UNDO
        GET.
        PRIVATE SET.

    /* The turns this player has taken. */
    DEFINE PUBLIC PROPERTY Turns AS INTEGER NO-UNDO
        GET.
        SET.

    /* The Debt the player owes. Nothing can be bought while there is any, and it does nothing else. */
    DEFINE PUBLIC PROPERTY Debt AS INTEGER NO-UNDO
        GET.
        SET.

    CONSTRUCTOR PUBLIC DominionPlayer(INPUT pcName AS CHARACTER):
        PlayerName = pcName.
        Deck = NEW CardZone().
        Hand = NEW CardZone().
        Discard = NEW CardZone().
        Played = NEW CardZone().
    END CONSTRUCTOR.

    /* How many of a card the player owns, wherever it is. */
    METHOD PUBLIC INTEGER OwnedCount(INPUT piCard AS INTEGER):
        RETURN Deck:CountOf(piCard) + Hand:CountOf(piCard) + Discard:CountOf(piCard) + Played:CountOf(piCard).
    END METHOD.

    /* How many cards the player owns in all. */
    METHOD PUBLIC INTEGER OwnedTotal():
        RETURN Deck:Total + Hand:Total + Discard:Total + Played:Total.
    END METHOD.

END CLASS.
