/* Thief: each other player reveals the top 2 cards of their deck. If they have Treasures there one is trashed, the thief choosing (stage 1, only when the two differ), and the thief may then keep it (stage 2, option 1 yes). The other cards are discarded. An attack. */
USING Progress.Lang.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.ThiefEffect FINAL IMPLEMENTS ICardEffect, IAttackEffect:

    METHOD PUBLIC VOID Play(INPUT poWorld AS DominionWorld):
        AttackFlow:Start(poWorld, INTEGER(CardKind:Thief)).
    END METHOD.

    METHOD PUBLIC LOGICAL Hit(INPUT poWorld AS DominionWorld, INPUT piSeat AS INTEGER):
        VAR INTEGER i.
        VAR INTEGER firstOne = ?.
        VAR INTEGER secondOne = ?.
        VAR INTEGER card.
        VAR DominionPlayer victim = poWorld:PlayerAt(piSeat).
        VAR CHARACTER seen = "".
        DO i = 1 TO 2:
            IF NOT poWorld:RefillDeck(piSeat) THEN LEAVE.
            card = victim:Deck:TakeTop().
            poWorld:Aside:AddCard(card).
            seen = seen + (IF seen = "" THEN "" ELSE " and ") + CardInfo:Title(card).
            IF CardInfo:IsTreasure(card) THEN
            DO:
                IF firstOne = ? THEN firstOne = card.
                ELSE IF card <> firstOne THEN secondOne = card.
            END.
        END.
        IF seen > "" THEN poWorld:Say(victim:PlayerName + " reveals " + seen).
        IF firstOne = ? THEN
        DO:
            poWorld:Aside:MoveAllTo(victim:Discard).
            RETURN FALSE.
        END.
        IF secondOne = ? THEN
        DO:
            Seize(poWorld, piSeat, firstOne).
            RETURN TRUE.
        END.
        poWorld:Ask(ChoiceKind:PickOption, poWorld:ActiveSeat, INTEGER(CardKind:Thief), 1, 1, 1, 2, "WHICH TREASURE IS TRASHED?").
        poWorld:Pending:Shown = STRING(firstOne) + "," + STRING(secondOne).
        RETURN TRUE.
    END METHOD.

    METHOD PUBLIC VOID Answer(INPUT poWorld AS DominionWorld, INPUT poAsked AS PendingChoice, INPUT pcPicks AS CHARACTER):
        VAR INTEGER pick = Picks:PickAt(pcPicks, 1).
        IF poAsked:Stage = 1 THEN
        DO:
            Seize(poWorld, AttackFlow:VictimSeat(poWorld), INTEGER(ENTRY(pick, poAsked:Shown))).
            RETURN.
        END.
        IF pick = 1 AND poWorld:GainFromTrash(poAsked:Seat, INTEGER(poAsked:Shown)) THEN
            poWorld:Say(poWorld:PlayerAt(poAsked:Seat):PlayerName + " keeps the " + CardInfo:Title(INTEGER(poAsked:Shown))).
        AttackFlow:Proceed(poWorld).
    END METHOD.

    /* Trashes the revealed treasure, discards what else was revealed and asks the thief whether to keep it. */
    METHOD PRIVATE VOID Seize(INPUT poWorld AS DominionWorld, INPUT piSeat AS INTEGER, INPUT piCard AS INTEGER):
        VAR DominionPlayer victim = poWorld:PlayerAt(piSeat).
        poWorld:Aside:TakeAt(poWorld:Aside:FindCard(piCard)).
        poWorld:Aside:MoveAllTo(victim:Discard).
        poWorld:TrashLoose(piSeat, piCard).
        poWorld:Say(victim:PlayerName + " loses " + CardInfo:Title(piCard)).
        poWorld:Ask(ChoiceKind:PickOption, poWorld:ActiveSeat, INTEGER(CardKind:Thief), 2, 1, 1, 2, "KEEP THE " + CAPS(CardInfo:Title(piCard)) + "?").
        poWorld:Pending:Shown = STRING(piCard).
    END METHOD.

END CLASS.
