/* The Sickness Prophecy: gain a Curse onto your deck, or discard 3 cards. */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.SicknessEffect FINAL IMPLEMENTS ICardEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
    END METHOD.

    METHOD PUBLIC STATIC VOID Offer(INPUT poWorld AS DominionWorld):
        poWorld:Ask(ChoiceKind:PickOption, poWorld:ActiveSeat, INTEGER(CardKind:SicknessAsk), 1, 1, 1, 2, "A CURSE ON YOUR DECK, OR DISCARD 3?").
    END METHOD.

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
        VAR INTEGER i.
        VAR INTEGER wanted.
        VAR CHARACTER ordered.
        VAR CHARACTER who = poWorld:PlayerAt(poAsked:Seat):PlayerName.
        IF poAsked:Stage = 1 THEN
        DO:
            IF Picks:PickAt(pcPicks, 1) = 1 THEN
            DO:
                IF poWorld:GainToDeck(poAsked:Seat, INTEGER(CardKind:Curse)) THEN poWorld:Say(who + " gains a Curse").
                RETURN.
            END.
            wanted = MINIMUM(poWorld:PlayerAt(poAsked:Seat):Hand:Total, DominionRules:SicknessDiscard()).
            IF wanted > 0 THEN
                poWorld:Ask(ChoiceKind:PickFromHand, poAsked:Seat, INTEGER(CardKind:SicknessAsk), 2, wanted, wanted, 0, "DISCARD " + STRING(wanted) + " CARDS").
            RETURN.
        END.
        ordered = Picks:HighestFirst(pcPicks).
        DO i = 1 TO Picks:Entries(pcPicks):
            poWorld:DiscardFromHand(poAsked:Seat, INTEGER(ENTRY(i, ordered))).
        END.
        poWorld:Say(who + " discards " + STRING(Picks:Entries(pcPicks))).
    END METHOD.

END CLASS.
