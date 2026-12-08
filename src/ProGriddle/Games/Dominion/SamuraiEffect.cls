/* Samurai: each other player discards down to 3 cards in hand, once. It stays in play, and gives +1 Coin at the start of each of your turns
   for the rest of the game. */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.SamuraiEffect FINAL IMPLEMENTS ICardEffect, IAttackEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
        VAR DominionPlayer who = poWorld:PlayerAt(poWorld:ActiveSeat).
        who:Stipends = who:Stipends + 1.
        AttackFlow:Start(poWorld, INTEGER(CardKind:Samurai)).
    END METHOD.

    METHOD PUBLIC LOGICAL Hit(INPUT poWorld AS DominionWorld, INPUT piSeat AS INTEGER):
        VAR INTEGER excess = poWorld:PlayerAt(piSeat):Hand:Total - DominionRules:MilitiaLimit().
        IF excess < 1 THEN RETURN FALSE.
        poWorld:Ask(ChoiceKind:PickFromHand, piSeat, INTEGER(CardKind:Samurai), 2, excess, excess, 0, "DISCARD DOWN TO 3 CARDS").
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
