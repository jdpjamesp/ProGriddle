/* Snake Witch: +1 Card, +1 Action. With no two cards alike in hand you may show it and return this to its pile, and then each other
   player gains a Curse. That part is an attack, so a Moat can block it. */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.SnakeWitchEffect FINAL IMPLEMENTS ICardEffect, IAttackEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
        poWorld:DrawCards(poWorld:ActiveSeat, 1).
        poWorld:Actions = poWorld:Actions + 1.
        IF poWorld:InSupply(INTEGER(CardKind:SnakeWitch)) AND AllDifferent(poWorld:PlayerAt(poWorld:ActiveSeat):Hand) THEN
            poWorld:Ask(ChoiceKind:PickOption, poWorld:ActiveSeat, INTEGER(CardKind:SnakeWitch), 1, 1, 1, 2, "RETURN SNAKE WITCH TO CURSE THE OTHERS?").
    END METHOD.

    METHOD PUBLIC LOGICAL Hit(INPUT poWorld AS DominionWorld, INPUT piSeat AS INTEGER):
        IF poWorld:GainCard(piSeat, INTEGER(CardKind:Curse)) THEN poWorld:Say(poWorld:PlayerAt(piSeat):PlayerName + " gains a Curse").
        RETURN FALSE.
    END METHOD.

    METHOD PRIVATE LOGICAL AllDifferent(INPUT poHand AS CardZone):
        VAR INTEGER i.
        DO i = 1 TO poHand:Total:
            IF poHand:CountOf(poHand:CardAt(i)) > 1 THEN RETURN FALSE.
        END.
        RETURN TRUE.
    END METHOD.

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
        VAR CardZone played = poWorld:PlayerAt(poAsked:Seat):Played.
        VAR INTEGER place.
        IF Picks:PickAt(pcPicks, 1) <> 1 THEN RETURN.
        /* a copy that has gone back already cannot go back again */
        place = played:FindCard(INTEGER(CardKind:SnakeWitch)).
        IF place = 0 THEN RETURN.
        played:TakeAt(place).
        poWorld:ReturnToPile(INTEGER(CardKind:SnakeWitch)).
        poWorld:Say(poWorld:PlayerAt(poAsked:Seat):PlayerName + " returns Snake Witch").
        AttackFlow:Start(poWorld, INTEGER(CardKind:SnakeWitch)).
    END METHOD.

END CLASS.
