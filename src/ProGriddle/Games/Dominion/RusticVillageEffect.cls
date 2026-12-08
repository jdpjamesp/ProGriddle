/* Rustic Village: +1 Card, +2 Actions. You may discard 2 cards for +1 Card. */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.RusticVillageEffect FINAL IMPLEMENTS ICardEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
        poWorld:DrawCards(poWorld:ActiveSeat, 1).
        poWorld:Actions = poWorld:Actions + 2.
        IF poWorld:PlayerAt(poWorld:ActiveSeat):Hand:Total < 2 THEN RETURN.
        poWorld:Ask(ChoiceKind:PickFromHand, poWorld:ActiveSeat, INTEGER(CardKind:RusticVillage), 1, 0, 2, 0, "DISCARD 2 CARDS FOR A NEW ONE?").
        poWorld:Pending:AllOrNone = TRUE.
    END METHOD.

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
        VAR INTEGER i.
        VAR CHARACTER ordered.
        IF Picks:Entries(pcPicks) = 0 THEN RETURN.
        ordered = Picks:HighestFirst(pcPicks).
        DO i = 1 TO 2:
            poWorld:DiscardFromHand(poAsked:Seat, INTEGER(ENTRY(i, ordered))).
        END.
        poWorld:DrawCards(poAsked:Seat, 1).
    END METHOD.

END CLASS.
