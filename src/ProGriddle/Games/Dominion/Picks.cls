/* Helpers for the answer to a question: a comma list such as "3,1" of hand positions, or the number of a card (for a pile), or the number of an option. Turn:Choose uses Problem to refuse a bad answer, and a card's effect uses HighestFirst to take cards out of a hand without the positions shifting under it. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.Picks FINAL:

    /* How many numbers the answer holds (an empty answer holds none). */
    METHOD PUBLIC STATIC INTEGER Entries(INPUT pcPicks AS CHARACTER):
        IF pcPicks = ? OR LENGTH(TRIM(pcPicks)) = 0 THEN RETURN 0.
        RETURN NUM-ENTRIES(pcPicks).
    END METHOD.

    /* The piIndex'th number (1 up) of the answer. */
    METHOD PUBLIC STATIC INTEGER PickAt(INPUT pcPicks AS CHARACTER, INPUT piIndex AS INTEGER):
        RETURN INTEGER(TRIM(ENTRY(piIndex, pcPicks))).
    END METHOD.

    /* The same numbers with the biggest first, so that taking cards out of a hand one by one never moves a position still to come. */
    METHOD PUBLIC STATIC CHARACTER HighestFirst(INPUT pcPicks AS CHARACTER):
        VAR INTEGER i.
        VAR INTEGER j.
        VAR INTEGER held.
        VAR INTEGER[100] numbers.
        VAR INTEGER n = Entries(pcPicks).
        VAR CHARACTER sorted = "".
        IF n > EXTENT(numbers) THEN UNDO, THROW NEW GridException("Too many picks: " + STRING(n)).
        DO i = 1 TO n:
            numbers[i] = PickAt(pcPicks, i).
        END.
        DO i = 1 TO n - 1:
            DO j = i + 1 TO n:
                IF numbers[j] > numbers[i] THEN
                    ASSIGN held = numbers[i]
                           numbers[i] = numbers[j]
                           numbers[j] = held.
            END.
        END.
        DO i = 1 TO n:
            sorted = sorted + (IF i = 1 THEN "" ELSE ",") + STRING(numbers[i]).
        END.
        RETURN sorted.
    END METHOD.

    /* What is wrong with an answer to the question waiting, or the empty string when it is fine: the wrong number of picks, a hand position that is not there or is repeated, a card the question does not allow, a pile that is empty or costs too much, an option that does not exist. */
    METHOD PUBLIC STATIC CHARACTER Problem(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
        VAR INTEGER i.
        VAR INTEGER j.
        VAR INTEGER pick.
        VAR INTEGER handTotal.
        VAR INTEGER n = Entries(pcPicks).
        IF n < poAsked:MinPicks OR n > poAsked:MaxPicks THEN
            RETURN "Pick " + STRING(poAsked:MinPicks) + " to " + STRING(poAsked:MaxPicks) + ", not " + STRING(n).
        IF poAsked:AllOrNone AND n > 0 AND n < poAsked:MaxPicks THEN RETURN "Pick " + STRING(poAsked:MaxPicks) + " or none".
        CASE poAsked:Kind:
            WHEN ChoiceKind:PickFromHand THEN
            DO:
                handTotal = (IF poAsked:FromDeckToo THEN poWorld:ReachTotal(poAsked:Seat) ELSE poWorld:PlayerAt(poAsked:Seat):Hand:Total).
                DO i = 1 TO n:
                    pick = PickAt(pcPicks, i).
                    IF pick < 1 OR pick > handTotal THEN RETURN "There is no card " + STRING(pick) + " in the hand".
                    IF NOT poAsked:Allows(poWorld:CardInReach(poAsked:Seat, pick)) THEN RETURN "That card cannot be picked here".
                    DO j = 1 TO i - 1:
                        IF PickAt(pcPicks, j) = pick THEN RETURN "Card " + STRING(pick) + " is picked twice".
                    END.
                END.
            END.
            WHEN ChoiceKind:PickFromSupply THEN
            DO:
                DO i = 1 TO n:
                    pick = PickAt(pcPicks, i).
                    IF poWorld:PileCount(pick) < 1 THEN RETURN "That pile is empty or not in the game".
                    IF poWorld:CostOf(pick) > poAsked:Allowance OR poWorld:DebtOf(pick) > poAsked:MaxDebt THEN RETURN "That card costs more than " + STRING(poAsked:Allowance).
                    IF poWorld:CostOf(pick) < poAsked:MinCost THEN RETURN "That card costs less than " + STRING(poAsked:MinCost).
                    IF NOT poAsked:Allows(pick) THEN RETURN "That card cannot be picked here".
                END.
            END.
            WHEN ChoiceKind:PickFromDiscard THEN
            DO:
                DO i = 1 TO n:
                    pick = PickAt(pcPicks, i).
                    IF poWorld:PlayerAt(poAsked:Seat):Discard:CountOf(pick) < 1 THEN RETURN "That card is not in the discard pile".
                END.
            END.
            WHEN ChoiceKind:PickOption THEN
            DO:
                DO i = 1 TO n:
                    pick = PickAt(pcPicks, i).
                    IF pick < 1 OR pick > poAsked:Allowance THEN RETURN "There is no option " + STRING(pick).
                    DO j = 1 TO i - 1:
                        IF PickAt(pcPicks, j) = pick THEN RETURN "Option " + STRING(pick) + " is picked twice".
                    END.
                END.
            END.
        END CASE.
        RETURN "".
    END METHOD.

END CLASS.
