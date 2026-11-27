/* Moat: +2 Cards. Its reaction (revealing it from the hand when another player attacks) is asked by AttackFlow, and the answer comes back here and is handed to AttackFlow. */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.MoatEffect FINAL IMPLEMENTS ICardEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
        poWorld:DrawCards(poWorld:ActiveSeat, 2).
    END METHOD.

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
        AttackFlow:Reacted(poWorld, poAsked, pcPicks).
    END METHOD.

END CLASS.
