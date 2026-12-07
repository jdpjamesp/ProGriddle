/* Festival: +2 Actions, +1 Buy, +2 Coins. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.FestivalEffect FINAL IMPLEMENTS ICardEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
        poWorld:Actions = poWorld:Actions + 2.
        poWorld:Buys = poWorld:Buys + 1.
        poWorld:Coins = poWorld:Coins + 2.
    END METHOD.

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
        UNDO, THROW NEW GridException("Festival asks no question").
    END METHOD.

END CLASS.
