/* Kitsune: choose two different ones of +2 Actions, +2 Coins, each other player gains a Curse, and gain a Silver. An attack, so a Moat
   can block the Curse. */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.KitsuneEffect FINAL IMPLEMENTS ICardEffect, IAttackEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
        poWorld:Ask(ChoiceKind:PickOption, poWorld:ActiveSeat, INTEGER(CardKind:Kitsune), 1, 2, 2, 4, "CHOOSE TWO").
    END METHOD.

    METHOD PUBLIC LOGICAL Hit(INPUT poWorld AS DominionWorld, INPUT piSeat AS INTEGER):
        IF poWorld:GainCard(piSeat, INTEGER(CardKind:Curse)) THEN poWorld:Say(poWorld:PlayerAt(piSeat):PlayerName + " gains a Curse").
        RETURN FALSE.
    END METHOD.

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
        VAR CHARACTER chosen = pcPicks.
        IF LOOKUP("1", chosen) > 0 THEN poWorld:Actions = poWorld:Actions + 2.
        IF LOOKUP("2", chosen) > 0 THEN poWorld:Coins = poWorld:Coins + 2.
        IF LOOKUP("4", chosen) > 0 THEN
            IF poWorld:GainCard(poAsked:Seat, INTEGER(CardKind:Silver)) THEN poWorld:Say(poWorld:PlayerAt(poAsked:Seat):PlayerName + " gains Silver").
        IF LOOKUP("3", chosen) > 0 THEN AttackFlow:Start(poWorld, INTEGER(CardKind:Kitsune)).
    END METHOD.

END CLASS.
