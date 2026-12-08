/* Fishmonger: +1 Buy, +1 Coin. */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.FishmongerEffect FINAL IMPLEMENTS ICardEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
        poWorld:Buys = poWorld:Buys + 1.
        poWorld:Coins = poWorld:Coins + 1.
    END METHOD.

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
    END METHOD.

END CLASS.
