/* What a computer player knows about the Events of Rising Sun: when one is better than what it would otherwise do, and which card of its hand
   to give to it. Continue is never bought: its 8 Debt costs more than it brings. It reads the world and never changes it. */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.RisingSense FINAL:

    /* The Event to buy now, as INTEGER(EventKind:Name), or ? for none. piWanted is the card that would be bought instead, or ?. */
    METHOD PUBLIC STATIC INTEGER ChooseEvent(INPUT poWorld AS DominionWorld, INPUT piWanted AS INTEGER):
        VAR DominionPlayer who = poWorld:PlayerAt(poWorld:ActiveSeat).
        VAR INTEGER coins = poWorld:Coins.
        VAR LOGICAL early.
        VAR LOGICAL idle.
        early = poWorld:PileCount(INTEGER(CardKind:Province)) > 4.
        /* nothing better in mind than a Silver, an Estate or nothing at all */
        idle = (piWanted = ?).
        IF NOT idle THEN idle = (piWanted = INTEGER(CardKind:Silver) OR piWanted = INTEGER(CardKind:Estate)).
        IF early AND coins = 7 AND MayBuy(poWorld, EventKind:Gather) THEN RETURN INTEGER(EventKind:Gather).
        IF early AND coins >= 2 AND coins <= 4 AND ActionsInPlay(poWorld) = 0 AND MayBuy(poWorld, EventKind:Amass)
           AND (Stocked(poWorld, CardKind:Witch) OR Stocked(poWorld, CardKind:Laboratory) OR Stocked(poWorld, CardKind:Market) OR Stocked(poWorld, CardKind:Kitsune)) THEN
            RETURN INTEGER(EventKind:Amass).
        IF poWorld:PileCount(INTEGER(CardKind:Province)) > 6 AND coins = 4 AND who:OwnedCount(INTEGER(CardKind:Gold)) = 0
           AND Stocked(poWorld, CardKind:Gold) AND MayBuy(poWorld, EventKind:Credit) AND NOT IsPanic(poWorld) THEN
            RETURN INTEGER(EventKind:Credit).
        IF NOT idle THEN RETURN ?.
        IF poWorld:GainsThisTurn >= 3 AND MayBuy(poWorld, EventKind:ReceiveTribute) THEN RETURN INTEGER(EventKind:ReceiveTribute).
        IF MayBuy(poWorld, EventKind:Practice) AND HoldsWorthDoubling(poWorld) THEN RETURN INTEGER(EventKind:Practice).
        IF MayBuy(poWorld, EventKind:Kintsugi) AND (who:Hand:FindCard(INTEGER(CardKind:Curse)) > 0
           OR (early AND who:GainedGold AND who:Hand:FindCard(INTEGER(CardKind:Estate)) > 0)) THEN
            RETURN INTEGER(EventKind:Kintsugi).
        IF early AND coins >= 3 AND MayBuy(poWorld, EventKind:Asceticism)
           AND (who:Hand:FindCard(INTEGER(CardKind:Curse)) > 0 OR who:Hand:FindCard(INTEGER(CardKind:Estate)) > 0) THEN
            RETURN INTEGER(EventKind:Asceticism).
        IF early AND ActionsInPlay(poWorld) > 0 AND MayBuy(poWorld, EventKind:SeaTrade)
           AND (who:Hand:FindCard(INTEGER(CardKind:Curse)) > 0 OR who:Hand:FindCard(INTEGER(CardKind:Estate)) > 0) THEN
            RETURN INTEGER(EventKind:SeaTrade).
        IF piWanted = ? AND MayBuy(poWorld, EventKind:Foresight) AND OwnsActions(poWorld) THEN RETURN INTEGER(EventKind:Foresight).
        RETURN ?.
    END METHOD.

    /* The hand position to trash for Kintsugi: a Curse, an Estate, a Copper, and failing those the cheapest card that is not a victory card. */
    METHOD PUBLIC STATIC CHARACTER KintsugiPick(INPUT poWorld AS DominionWorld, INPUT piSeat AS INTEGER):
        VAR CardZone hand = poWorld:PlayerAt(piSeat):Hand.
        VAR INTEGER i.
        VAR INTEGER found.
        VAR INTEGER cheapest = 1.
        found = hand:FindCard(INTEGER(CardKind:Curse)).
        IF found = 0 THEN found = hand:FindCard(INTEGER(CardKind:Estate)).
        IF found = 0 THEN found = hand:FindCard(INTEGER(CardKind:Copper)).
        IF found > 0 THEN RETURN STRING(found).
        DO i = 2 TO hand:Total:
            IF CardInfo:Points(hand:CardAt(i)) <= 0
               AND (CardInfo:Points(hand:CardAt(cheapest)) > 0 OR CardInfo:Cost(hand:CardAt(i)) < CardInfo:Cost(hand:CardAt(cheapest))) THEN
                cheapest = i.
        END.
        RETURN STRING(cheapest).
    END METHOD.

    METHOD PRIVATE STATIC LOGICAL IsPanic(INPUT poWorld AS DominionWorld):
        IF poWorld:Prophecy = ? THEN RETURN FALSE.
        RETURN poWorld:Prophecy = INTEGER(ProphecyKind:Panic).
    END METHOD.

    METHOD PRIVATE STATIC LOGICAL MayBuy(INPUT poWorld AS DominionWorld, INPUT poEvent AS EventKind):
        RETURN EventEffect:CanBuy(poWorld, poEvent).
    END METHOD.

    METHOD PRIVATE STATIC LOGICAL Stocked(INPUT poWorld AS DominionWorld, INPUT poCard AS CardKind):
        RETURN poWorld:PileCount(INTEGER(poCard)) > 0.
    END METHOD.

    METHOD PRIVATE STATIC INTEGER ActionsInPlay(INPUT poWorld AS DominionWorld):
        VAR CardZone played = poWorld:PlayerAt(poWorld:ActiveSeat):Played.
        VAR INTEGER i.
        VAR INTEGER found.
        DO i = 1 TO played:Total:
            IF poWorld:IsAction(played:CardAt(i)) THEN found = found + 1.
        END.
        RETURN found.
    END METHOD.

    /* An unplayed card that does something without Treasures to follow it: an attack or a gain. */
    METHOD PRIVATE STATIC LOGICAL HoldsWorthDoubling(INPUT poWorld AS DominionWorld):
        VAR INTEGER i.
        DO i = 1 TO poWorld:ReachTotal(poWorld:ActiveSeat):
            CASE CardKind:GetEnum(poWorld:CardInReach(poWorld:ActiveSeat, i)):
                WHEN CardKind:Witch OR WHEN CardKind:Workshop OR WHEN CardKind:SnakeWitch OR WHEN CardKind:Kitsune THEN RETURN TRUE.
            END CASE.
        END.
        RETURN FALSE.
    END METHOD.

    METHOD PRIVATE STATIC LOGICAL OwnsActions(INPUT poWorld AS DominionWorld):
        VAR DominionPlayer who = poWorld:PlayerAt(poWorld:ActiveSeat).
        VAR INTEGER i.
        VAR INTEGER card.
        DO i = 1 TO poWorld:SupplyTotal:
            card = poWorld:SupplyCardAt(i).
            IF CardInfo:IsAction(card) AND who:OwnedCount(card) > 0 THEN RETURN TRUE.
        END.
        RETURN FALSE.
    END METHOD.

END CLASS.
