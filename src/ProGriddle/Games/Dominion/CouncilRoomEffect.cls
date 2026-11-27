/* Council Room: +4 Cards, +1 Buy. Each other player draws a card. Asks no question. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.CouncilRoomEffect FINAL IMPLEMENTS ICardEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
        VAR INTEGER seat.
        poWorld:DrawCards(poWorld:ActiveSeat, 4).
        poWorld:Buys = poWorld:Buys + 1.
        DO seat = 1 TO poWorld:PlayerCount:
            IF seat <> poWorld:ActiveSeat THEN poWorld:DrawCards(seat, 1).
        END.
    END METHOD.

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
        UNDO, THROW NEW GridException("Council Room asks no question").
    END METHOD.

END CLASS.
