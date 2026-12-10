/* What lasts beyond the turn it was played in: which cards stay in play at Clean-up, and what is waiting for the start of a turn. A card
   that played a Duration card extra times (a Throne Room, a Daimyo) stays in play as long as that card does. */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.Durations FINAL:

    /* piReplayer is going to play piCard an extra time, for the active player. */
    METHOD PUBLIC STATIC VOID Replayed(INPUT poWorld AS DominionWorld, INPUT piReplayer AS INTEGER, INPUT piCard AS INTEGER):
        VAR DominionPlayer who = poWorld:PlayerAt(poWorld:ActiveSeat).
        IF NOT CardInfo:IsDuration(piCard) THEN RETURN.
        IF piCard = INTEGER(CardKind:Samurai) THEN who:Anchors:AddCard(piReplayer).
        ELSE who:Lingering:AddCard(piReplayer).
    END METHOD.

    /* The start of the active player's turn: the cards held back come to hand, the Samurai pay, and the cards gained under Rapid Expansion
       and the Riverboats' plays are queued for Turn:Settle. */
    METHOD PUBLIC STATIC VOID TurnBegins(INPUT poWorld AS DominionWorld):
        VAR DominionPlayer who = poWorld:PlayerAt(poWorld:ActiveSeat).
        who:Bided:MoveAllTo(who:Hand).
        poWorld:Coins = poWorld:Coins + who:Stipends.
        who:Coming:MoveAllTo(poWorld:Arriving).
        poWorld:BoatPlays = who:BoatsDue.
        who:BoatsDue = 0.
    END METHOD.

    /* Clean-up: discards the cards in play, but for those with something still to do. */
    METHOD PUBLIC STATIC VOID ClearPlayed(INPUT poWorld AS DominionWorld):
        VAR DominionPlayer who = poWorld:PlayerAt(poWorld:ActiveSeat).
        VAR CardZone staying = NEW CardZone().
        VAR CardZone anchored = NEW CardZone().
        VAR CardZone lingering = NEW CardZone().
        VAR INTEGER i.
        VAR INTEGER card.
        VAR LOGICAL fresh.
        VAR LOGICAL stays.
        DO i = 1 TO who:Anchors:Total:
            anchored:AddCard(who:Anchors:CardAt(i)).
        END.
        who:Lingering:MoveAllTo(lingering).
        DO i = 1 TO who:Played:Total:
            card = who:Played:CardAt(i).
            fresh = (i > who:Held).
            IF card = INTEGER(CardKind:Samurai) THEN stays = TRUE.
            ELSE IF card = INTEGER(CardKind:Riverboat) THEN stays = (fresh AND who:BoatsDue > 0).
            ELSE
            DO:
                stays = Claim(anchored, card).
                IF NOT stays AND fresh THEN stays = Claim(lingering, card).
            END.
            IF stays THEN staying:AddCard(card).
            /* Panic: a Treasure leaving play goes back to its pile */
            ELSE IF CardInfo:IsTreasure(card) AND poWorld:ProphecyActive(ProphecyKind:Panic) AND poWorld:InSupply(card) THEN poWorld:ReturnToPile(card).
            ELSE who:Discard:AddCard(card).
        END.
        who:Played:RemoveAll().
        staying:MoveAllTo(who:Played).
        who:Held = who:Played:Total.
    END METHOD.

    /* True when the card is among those waiting to be claimed, and takes it out of them. */
    METHOD PRIVATE STATIC LOGICAL Claim(INPUT poWaiting AS CardZone, INPUT piCard AS INTEGER):
        VAR INTEGER place = poWaiting:FindCard(piCard).
        IF place = 0 THEN RETURN FALSE.
        poWaiting:TakeAt(place).
        RETURN TRUE.
    END METHOD.

END CLASS.
