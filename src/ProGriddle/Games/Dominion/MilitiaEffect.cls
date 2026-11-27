/* Militia: +2 Coins. Each other player discards down to 3 cards in hand (they choose which). An attack: a Moat can block it, and each player hit with more than 3 cards is asked what to discard. */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.MilitiaEffect FINAL IMPLEMENTS ICardEffect, IAttackEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
        poWorld:Coins = poWorld:Coins + 2.
        AttackFlow:Start(poWorld, INTEGER(CardKind:Militia)).
    END METHOD.

    METHOD PUBLIC LOGICAL Hit(INPUT poWorld AS DominionWorld, INPUT piSeat AS INTEGER):
        VAR INTEGER excess = poWorld:PlayerAt(piSeat):Hand:Total - DominionRules:MilitiaLimit().
        IF excess < 1 THEN RETURN FALSE.
        poWorld:Ask(ChoiceKind:PickFromHand, piSeat, INTEGER(CardKind:Militia), 2, excess, excess, 0, "DISCARD DOWN TO 3 CARDS").
        RETURN TRUE.
    END METHOD.

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
        VAR INTEGER i.
        VAR INTEGER discarded = Picks:Entries(pcPicks).
        VAR CHARACTER ordered = Picks:HighestFirst(pcPicks).
        DO i = 1 TO discarded:
            poWorld:DiscardFromHand(poAsked:Seat, INTEGER(ENTRY(i, ordered))).
        END.
        poWorld:Say(poWorld:PlayerAt(poAsked:Seat):PlayerName + " discards " + STRING(discarded)).
        AttackFlow:Proceed(poWorld).
    END METHOD.

END CLASS.
