/* Spy: +1 Card, +1 Action. Each player, you first, reveals the top card of their deck and you choose whether it is discarded (option 1) or put back (option 2). An attack on the others, so a Moat can block it. Stage 1 is your own card, stage 2 another player's. */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.SpyEffect FINAL IMPLEMENTS ICardEffect, IAttackEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
        poWorld:DrawCards(poWorld:ActiveSeat, 1).
        poWorld:Actions = poWorld:Actions + 1.
        IF NOT Look(poWorld, poWorld:ActiveSeat, 1) THEN AttackFlow:Start(poWorld, INTEGER(CardKind:Spy)).
    END METHOD.

    METHOD PUBLIC LOGICAL Hit(INPUT poWorld AS DominionWorld, INPUT piSeat AS INTEGER):
        RETURN Look(poWorld, piSeat, 2).
    END METHOD.

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
        VAR INTEGER seat = (IF poAsked:Stage = 1 THEN poAsked:Seat ELSE AttackFlow:VictimSeat(poWorld)).
        VAR DominionPlayer owner = poWorld:PlayerAt(seat).
        VAR INTEGER card.
        IF Picks:PickAt(pcPicks, 1) = 1 THEN
        DO:
            card = owner:Deck:TakeTop().
            owner:Discard:AddCard(card).
            poWorld:Events:Add(DominionDeed:Discarded, seat, card, 0).
            poWorld:Say(owner:PlayerName + " discards " + CardInfo:Title(card)).
        END.
        IF poAsked:Stage = 1 THEN AttackFlow:Start(poWorld, INTEGER(CardKind:Spy)).
        ELSE AttackFlow:Proceed(poWorld).
    END METHOD.

    /* Asks the active player about the top card of a seat's deck. False when that seat has no card to show. */
    METHOD PRIVATE LOGICAL Look(INPUT poWorld AS DominionWorld, INPUT piSeat AS INTEGER, INPUT piStage AS INTEGER):
        VAR DominionPlayer owner = poWorld:PlayerAt(piSeat).
        VAR CHARACTER whose.
        IF NOT poWorld:RefillDeck(piSeat) THEN RETURN FALSE.
        whose = (IF piStage = 1 OR owner:PlayerName = "You" THEN "YOUR" ELSE CAPS(owner:PlayerName) + "'S").
        poWorld:Ask(ChoiceKind:PickOption, poWorld:ActiveSeat, INTEGER(CardKind:Spy), piStage, 1, 1, 2, "DISCARD " + whose + " TOP CARD?").
        poWorld:Pending:Shown = STRING(owner:Deck:CardAt(owner:Deck:Total)).
        RETURN TRUE.
    END METHOD.

END CLASS.
