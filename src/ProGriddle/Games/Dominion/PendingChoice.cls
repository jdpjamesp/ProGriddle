/* A question the game is waiting for a player to answer: what kind, who answers (Seat), which card asked (Source), where the card's effect has got to (Stage, private to that card), how many picks are allowed (MinPicks to MaxPicks), a number the card needs (Allowance: the most a gained card may cost), and the hint line for the screen. A card may then narrow what can be picked (Filter) and name cards for the one answering to look at (Shown). The turn does not move on until it is answered through Turn:Choose. */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.PendingChoice FINAL:

    DEFINE PUBLIC PROPERTY Kind AS ChoiceKind NO-UNDO
        GET.
        PRIVATE SET.

    /* The seat (1 to 4) of the player who must answer. */
    DEFINE PUBLIC PROPERTY Seat AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    /* The card that asked, as INTEGER(CardKind:Name). */
    DEFINE PUBLIC PROPERTY Source AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    DEFINE PUBLIC PROPERTY Stage AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    DEFINE PUBLIC PROPERTY MinPicks AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    DEFINE PUBLIC PROPERTY MaxPicks AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    /* For a pile to gain from: the most the card may cost. */
    DEFINE PUBLIC PROPERTY Allowance AS INTEGER NO-UNDO
        GET.
        PRIVATE SET.

    /* For a pile to gain from: the least the card may cost, 0 unless the card sets it. */
    DEFINE PUBLIC PROPERTY MinCost AS INTEGER NO-UNDO
        GET.
        SET.

    /* For a pile to gain from: the most Debt its cost may hold, 0 unless the card sets it. "Up to 4" never includes Debt. */
    DEFINE PUBLIC PROPERTY MaxDebt AS INTEGER NO-UNDO
        GET.
        SET.

    /* For a pick from the hand: true when the Shadow cards in the deck may be picked too, as for a card that plays one. */
    DEFINE PUBLIC PROPERTY FromDeckToo AS LOGICAL NO-UNDO
        GET.
        SET.

    /* For a pick from the hand: true when it is MaxPicks cards or none at all. */
    DEFINE PUBLIC PROPERTY AllOrNone AS LOGICAL NO-UNDO
        GET.
        SET.

    /* The hint line the screen shows while the question is open. */
    DEFINE PUBLIC PROPERTY HintText AS CHARACTER NO-UNDO
        GET.
        PRIVATE SET.

    /* Which cards of the hand or the supply may be picked. */
    DEFINE PUBLIC PROPERTY Filter AS CardFilter NO-UNDO
        GET.
        SET.

    /* Cards shown to the one answering, as a comma list of card numbers (empty for none). */
    DEFINE PUBLIC PROPERTY Shown AS CHARACTER NO-UNDO
        GET.
        SET.

    CONSTRUCTOR PUBLIC PendingChoice(INPUT poKind AS ChoiceKind, INPUT piSeat AS INTEGER, INPUT piSource AS INTEGER, INPUT piStage AS INTEGER, INPUT piMinPicks AS INTEGER, INPUT piMaxPicks AS INTEGER, INPUT piAllowance AS INTEGER, INPUT pcHint AS CHARACTER):
        Kind = poKind.
        Seat = piSeat.
        Source = piSource.
        Stage = piStage.
        MinPicks = piMinPicks.
        MaxPicks = piMaxPicks.
        Allowance = piAllowance.
        HintText = pcHint.
        Filter = CardFilter:AnyCard.
        Shown = "".
    END CONSTRUCTOR.

    /* Cards that may not be picked, as a comma list of card numbers (empty for none). */
    DEFINE PUBLIC PROPERTY Excluded AS CHARACTER NO-UNDO INITIAL ""
        GET.
        SET.

    /* True under Enlightenment, when a question for an Action may be answered with a Treasure. */
    DEFINE PUBLIC PROPERTY TreasuresAreActions AS LOGICAL NO-UNDO
        GET.
        SET.

    /* True when the filter lets the card be picked. */
    METHOD PUBLIC LOGICAL Allows(INPUT piCard AS INTEGER):
        IF LENGTH(Excluded) > 0 AND LOOKUP(STRING(piCard), Excluded) > 0 THEN RETURN FALSE.
        IF TreasuresAreActions AND CardInfo:IsTreasure(piCard) AND (Filter = CardFilter:ActionCards OR Filter = CardFilter:PeacefulActions) THEN RETURN TRUE.
        RETURN CardInfo:Matches(piCard, Filter).
    END METHOD.

END CLASS.
