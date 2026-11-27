/* Village: +1 Card, +2 Actions. Asks no question. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.VillageEffect FINAL IMPLEMENTS ICardEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
        poWorld:DrawCards(poWorld:ActiveSeat, 1).
        poWorld:Actions = poWorld:Actions + 2.
    END METHOD.

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
        UNDO, THROW NEW GridException("Village asks no question").
    END METHOD.

END CLASS.
