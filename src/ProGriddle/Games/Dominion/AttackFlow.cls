/* Works an attack card through the other players one at a time, in turn order after the attacker. A player holding a Moat is asked whether to reveal it; a player who does is skipped. Everyone else is hit through the attack card's IAttackEffect. A question can pause the flow at any player, and the card's Answer (or the Moat's) carries on with Proceed. The state is in the world (AttackCard and AttackCursor), so it survives the pause. */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.AttackFlow FINAL:

    /* Begins an attack with a card (as INTEGER(CardKind:Name)) by the active player. */
    METHOD PUBLIC STATIC VOID Start(INPUT poWorld AS DominionWorld, INPUT piCard AS INTEGER):
        poWorld:AttackCard = piCard.
        poWorld:AttackCursor = 0.
        Proceed(poWorld).
    END METHOD.

    /* Carries on with the next player who has not been dealt with, until a question stops it or every other player has been. */
    METHOD PUBLIC STATIC VOID Proceed(INPUT poWorld AS DominionWorld):
        VAR INTEGER seat.
        DO WHILE poWorld:AttackCursor < poWorld:PlayerCount - 1:
            poWorld:AttackCursor = poWorld:AttackCursor + 1.
            seat = VictimSeat(poWorld).
            IF poWorld:HasInHand(seat, INTEGER(CardKind:Moat)) THEN
            DO:
                poWorld:Ask(ChoiceKind:PickOption, seat, INTEGER(CardKind:Moat), 1, 1, 1, 2, "REVEAL MOAT TO BLOCK THE ATTACK? 1 YES, 2 NO").
                RETURN.
            END.
            IF HitSeat(poWorld, seat) THEN RETURN.
        END.
        poWorld:AttackCard = ?.
    END METHOD.

    /* The seat the attack has got to, for a card that asks the attacker about it. */
    METHOD PUBLIC STATIC INTEGER VictimSeat(INPUT poWorld AS DominionWorld):
        RETURN ((poWorld:ActiveSeat - 1 + poWorld:AttackCursor) MODULO poWorld:PlayerCount) + 1.
    END METHOD.

    /* The answer to a Moat question: option 1 reveals it and the player is skipped, option 2 does not and the attack hits. */
    METHOD PUBLIC STATIC VOID Reacted(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
        IF Picks:PickAt(pcPicks, 1) = 1 THEN
        DO:
            poWorld:Say(poWorld:PlayerAt(poAsked:Seat):PlayerName + " reveals Moat").
            poWorld:Events:Add(DominionDeed:Blocked, poAsked:Seat, INTEGER(CardKind:Moat), 0).
            Proceed(poWorld).
        END.
        ELSE IF NOT HitSeat(poWorld, poAsked:Seat) THEN Proceed(poWorld).
    END METHOD.

    METHOD PRIVATE STATIC LOGICAL HitSeat(INPUT poWorld AS DominionWorld, INPUT piSeat AS INTEGER):
        RETURN CardCatalog:AttackFor(poWorld:AttackCard):Hit(poWorld, piSeat).
    END METHOD.

END CLASS.
