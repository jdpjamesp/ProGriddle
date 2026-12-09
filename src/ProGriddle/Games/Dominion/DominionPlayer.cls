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

    /* How many of the cards in play, from the bottom, were left there from earlier turns. */
    DEFINE PUBLIC PROPERTY Held AS INTEGER NO-UNDO
        GET.
        SET.

    /* The Coins the Samurai played so far give at the start of each turn. */
    DEFINE PUBLIC PROPERTY Stipends AS INTEGER NO-UNDO
        GET.
        SET.

    /* The plays the Riverboats owe at the start of the next turn. */
    DEFINE PUBLIC PROPERTY BoatsDue AS INTEGER NO-UNDO
        GET.
        SET.

    /* The cards in play that stay for good because they played a Samurai extra times, as card numbers. They are in Played. */
    DEFINE PUBLIC PROPERTY Anchors AS CardZone NO-UNDO
        GET.
        PRIVATE SET.

    /* The same for one more turn only (they played a Riverboat extra times). */
    DEFINE PUBLIC PROPERTY Lingering AS CardZone NO-UNDO
        GET.
        PRIVATE SET.

    /* The hand set aside by Biding Time, for the start of the next turn. */
    DEFINE PUBLIC PROPERTY Bided AS CardZone NO-UNDO
        GET.
        PRIVATE SET.

    /* The cards gained under Rapid Expansion, to be played at the start of the next turn. */
    DEFINE PUBLIC PROPERTY Coming AS CardZone NO-UNDO
        GET.
        PRIVATE SET.

    /* The card Foresight set aside, which goes into the hand when the next one is drawn. */
    DEFINE PUBLIC PROPERTY Foreseen AS CardZone NO-UNDO
        GET.
        PRIVATE SET.

    /* True once the player has gained a Gold this game (Kintsugi asks). */
    DEFINE PUBLIC PROPERTY GainedGold AS LOGICAL NO-UNDO
        GET.
        SET.

    CONSTRUCTOR PUBLIC DominionPlayer(INPUT pcName AS CHARACTER):
        PlayerName = pcName.
        Deck = NEW CardZone().
        Hand = NEW CardZone().
        Discard = NEW CardZone().
        Played = NEW CardZone().
        Anchors = NEW CardZone().
        Lingering = NEW CardZone().
        Bided = NEW CardZone().
        Coming = NEW CardZone().
        Foreseen = NEW CardZone().
    END CONSTRUCTOR.

    /* How many of a card the player owns, wherever it is. */
    METHOD PUBLIC INTEGER OwnedCount(INPUT piCard AS INTEGER):
        RETURN Deck:CountOf(piCard) + Hand:CountOf(piCard) + Discard:CountOf(piCard) + Played:CountOf(piCard) + Bided:CountOf(piCard) + Coming:CountOf(piCard) + Foreseen:CountOf(piCard).
    END METHOD.

    /* How many cards the player owns in all. */
    METHOD PUBLIC INTEGER OwnedTotal():
        RETURN Deck:Total + Hand:Total + Discard:Total + Played:Total + Bided:Total + Coming:Total + Foreseen:Total.
    END METHOD.

END CLASS.
