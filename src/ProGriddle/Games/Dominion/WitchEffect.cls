/* Witch: +2 Cards, and each other player gains a Curse (while there are any). An attack, so a Moat can block it. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.WitchEffect FINAL IMPLEMENTS ICardEffect, IAttackEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
        poWorld:DrawCards(poWorld:ActiveSeat, 2).
        AttackFlow:Start(poWorld, INTEGER(CardKind:Witch)).
    END METHOD.

    METHOD PUBLIC LOGICAL Hit(INPUT poWorld AS DominionWorld, INPUT piSeat AS INTEGER):
        IF poWorld:GainCard(piSeat, INTEGER(CardKind:Curse)) THEN poWorld:Say(poWorld:PlayerAt(piSeat):PlayerName + " gains a Curse").
        RETURN FALSE.
    END METHOD.

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
        UNDO, THROW NEW GridException("Witch asks no question").
    END METHOD.

END CLASS.
