/* Cellar: +1 Action. Discard any number of cards, then draw that many. The player is asked which cards to discard (none is allowed). */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.CellarEffect FINAL IMPLEMENTS ICardEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
        VAR INTEGER handTotal = poWorld:PlayerAt(poWorld:ActiveSeat):Hand:Total.
        poWorld:Actions = poWorld:Actions + 1.
        IF handTotal > 0 THEN
            poWorld:Ask(ChoiceKind:PickFromHand, poWorld:ActiveSeat, INTEGER(CardKind:Cellar), 1, 0, handTotal, 0, "DISCARD ANY NUMBER OF CARDS, THEN DRAW THAT MANY").
    END METHOD.

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
        VAR INTEGER i.
        VAR INTEGER discarded = Picks:Entries(pcPicks).
        VAR CHARACTER ordered = Picks:HighestFirst(pcPicks).
        DO i = 1 TO discarded:
            poWorld:DiscardFromHand(poAsked:Seat, INTEGER(ENTRY(i, ordered))).
        END.
        poWorld:DrawCards(poAsked:Seat, discarded).
        poWorld:Say(poWorld:PlayerAt(poAsked:Seat):PlayerName + " discards " + STRING(discarded) + " and draws " + STRING(discarded)).
    END METHOD.

END CLASS.
