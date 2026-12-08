/* Imperial Envoy: +5 cards, +1 buy, and take 2 Debt. */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.ImperialEnvoyEffect FINAL IMPLEMENTS ICardEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
        poWorld:DrawCards(poWorld:ActiveSeat, 5).
        poWorld:Buys = poWorld:Buys + 1.
        poWorld:TakeDebt(poWorld:ActiveSeat, 2).
    END METHOD.

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
    END METHOD.

END CLASS.
