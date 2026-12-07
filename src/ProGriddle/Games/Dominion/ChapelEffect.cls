/* Chapel: trash up to 4 cards from your hand. */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.ChapelEffect FINAL IMPLEMENTS ICardEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
        VAR INTEGER held = poWorld:PlayerAt(poWorld:ActiveSeat):Hand:Total.
        IF held > 0 THEN
            poWorld:Ask(ChoiceKind:PickFromHand, poWorld:ActiveSeat, INTEGER(CardKind:Chapel), 1, 0, MINIMUM(held, 4), 0, "TRASH UP TO 4 CARDS").
    END METHOD.

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
        VAR INTEGER i.
        VAR INTEGER trashed = Picks:Entries(pcPicks).
        VAR CHARACTER ordered = Picks:HighestFirst(pcPicks).
        DO i = 1 TO trashed:
            poWorld:TrashFromHand(poAsked:Seat, INTEGER(ENTRY(i, ordered))).
        END.
        poWorld:Say(poWorld:PlayerAt(poAsked:Seat):PlayerName + " trashes " + STRING(trashed) + " card" + (IF trashed = 1 THEN "" ELSE "s")).
    END METHOD.

END CLASS.
