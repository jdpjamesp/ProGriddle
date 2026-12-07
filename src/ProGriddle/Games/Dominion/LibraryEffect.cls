/* Library: draw until you have 7 cards in hand. Each Action drawn may be set aside; those are discarded once the drawing is done. */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.LibraryEffect FINAL IMPLEMENTS ICardEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
        DrawOn(poWorld).
    END METHOD.

    /* Option 1 sets aside the Action just drawn (the last card of the hand), option 2 keeps it. */
    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
        VAR CardZone hand = poWorld:PlayerAt(poAsked:Seat):Hand.
        IF Picks:PickAt(pcPicks, 1) = 1 THEN poWorld:Aside:AddCard(hand:TakeTop()).
        DrawOn(poWorld).
    END METHOD.

    METHOD PRIVATE VOID DrawOn(INPUT poWorld AS DominionWorld):
        VAR INTEGER card.
        VAR INTEGER seat = poWorld:ActiveSeat.
        VAR DominionPlayer who = poWorld:PlayerAt(seat).
        DO WHILE who:Hand:Total < 7:
            IF poWorld:DrawCards(seat, 1) = 0 THEN LEAVE.
            card = who:Hand:CardAt(who:Hand:Total).
            IF CardInfo:IsAction(card) THEN
            DO:
                poWorld:Ask(ChoiceKind:PickOption, seat, INTEGER(CardKind:Library), 1, 1, 1, 2, "SET ASIDE " + CAPS(CardInfo:Title(card)) + "?").
                poWorld:Pending:Shown = STRING(card).
                RETURN.
            END.
        END.
        poWorld:Aside:MoveAllTo(who:Discard).
    END METHOD.

END CLASS.
