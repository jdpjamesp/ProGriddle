/* A question the game is waiting for a player to answer: what kind, who answers (Seat), which card asked (Source), where the card's effect has got to (Stage, private to that card), how many picks are allowed (MinPicks to MaxPicks), a number the card needs (Allowance: the most a gained card may cost), and the hint line for the screen. The turn does not move on until it is answered through Turn:Choose. */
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

    /* The hint line the screen shows while the question is open. */
    DEFINE PUBLIC PROPERTY HintText AS CHARACTER NO-UNDO
        GET.
        PRIVATE SET.

    CONSTRUCTOR PUBLIC PendingChoice(INPUT poKind AS ChoiceKind, INPUT piSeat AS INTEGER, INPUT piSource AS INTEGER, INPUT piStage AS INTEGER, INPUT piMinPicks AS INTEGER, INPUT piMaxPicks AS INTEGER, INPUT piAllowance AS INTEGER, INPUT pcHint AS CHARACTER):
        Kind = poKind.
        Seat = piSeat.
        Source = piSource.
        Stage = piStage.
        MinPicks = piMinPicks.
        MaxPicks = piMaxPicks.
        Allowance = piAllowance.
        HintText = pcHint.
    END CONSTRUCTOR.

END CLASS.
