/* Daimyo: +1 Card, +1 Action. The next time you play an Action card that is not a Command this turn, it is played again afterwards. */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DaimyoEffect FINAL IMPLEMENTS ICardEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
        poWorld:DrawCards(poWorld:ActiveSeat, 1).
        poWorld:Actions = poWorld:Actions + 1.
        poWorld:Daimyos = poWorld:Daimyos + 1.
    END METHOD.

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
    END METHOD.

END CLASS.
