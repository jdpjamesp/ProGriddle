/* Market: +1 Card, +1 Action, +1 Buy, +1 Coin. Asks no question. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.MarketEffect FINAL IMPLEMENTS ICardEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
        poWorld:DrawCards(poWorld:ActiveSeat, 1).
        poWorld:Actions = poWorld:Actions + 1.
        poWorld:Buys = poWorld:Buys + 1.
        poWorld:Coins = poWorld:Coins + 1.
    END METHOD.

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
        UNDO, THROW NEW GridException("Market asks no question").
    END METHOD.

END CLASS.
