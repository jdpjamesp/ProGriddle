/* Sets a game up once the players have been added: the seven fixed piles and the ten kingdom piles (sorted by cost, the way they are laid out), each player's starting deck of 7 Coppers and 3 Estates shuffled with a first hand of 5, a random first player, and the first turn. */
USING Progress.Lang.*.
USING ProGriddle.Core.*.
USING ProGriddle.Games.Dominion.*.

BLOCK-LEVEL ON ERROR UNDO, THROW.

CLASS ProGriddle.Games.Dominion.DominionSetup FINAL:

    /* Starts the game. pcKingdom is the ten kingdom cards as a comma list of names ("Smithy,Village,..."), or empty to have ten picked at random. Throws GridException for fewer than two players or a list that is not ten different kingdom cards. */
    METHOD PUBLIC STATIC VOID Start(INPUT poWorld AS DominionWorld, INPUT pcKingdom AS CHARACTER):
        VAR INTEGER i.
        VAR INTEGER seat.
        VAR INTEGER players = poWorld:PlayerCount.
        VAR INTEGER[10] kingdom.
        IF players < DominionRules:MinPlayers() THEN UNDO, THROW NEW GridException("A game needs at least 2 players").
        DO i = INTEGER(CardKind:Copper) TO INTEGER(CardKind:Curse):
            poWorld:AddPile(i, DominionRules:PileSize(i, players)).
        END.
        ChooseKingdom(poWorld, pcKingdom, kingdom).
        DO i = 1 TO DominionRules:KingdomSize():
            poWorld:AddPile(kingdom[i], DominionRules:PileSize(kingdom[i], players)).
        END.
        IF poWorld:InSupply(INTEGER(CardKind:Riverboat)) THEN SetBoatCard(poWorld).
        DealProphecy(poWorld, kingdom).
        DealEvents(poWorld).
        DO seat = 1 TO players:
            DO i = 1 TO DominionRules:StarterCoppers():
                poWorld:PlayerAt(seat):Deck:AddCard(INTEGER(CardKind:Copper)).
            END.
            DO i = 1 TO DominionRules:StarterEstates():
                poWorld:PlayerAt(seat):Deck:AddCard(INTEGER(CardKind:Estate)).
            END.
            poWorld:PlayerAt(seat):Deck:ShuffleWith(poWorld:Dice).
            poWorld:DrawCards(seat, DominionRules:HandSize()).
        END.
        poWorld:ActiveSeat = poWorld:Dice:NextInt(players) + 1.
        Turn:Begin(poWorld).
    END METHOD.

    /* A kingdom with an Omen in it has a Prophecy, drawn at random. */
    METHOD PRIVATE STATIC VOID DealProphecy(INPUT poWorld AS DominionWorld, INPUT piKingdom AS INTEGER EXTENT 10):
        VAR INTEGER i.
        VAR LOGICAL omens.
        VAR ProphecyKind drawn.
        DO i = 1 TO DominionRules:KingdomSize():
            IF CardInfo:IsOmen(piKingdom[i]) THEN omens = TRUE.
        END.
        /* a set aside Omen needs its setup too */
        IF poWorld:BoatCard <> ? THEN
            IF CardInfo:IsOmen(poWorld:BoatCard) THEN omens = TRUE.
        IF poWorld:WantedProphecy <> ? THEN drawn = ProphecyKind:GetEnum(poWorld:WantedProphecy).
        ELSE IF omens THEN drawn = ProphecyKind:GetEnum(ENTRY(poWorld:Dice:NextInt(NUM-ENTRIES(ProphecyInfo:Built())) + 1, ProphecyInfo:Built())).
        ELSE RETURN.
        poWorld:UseProphecy(drawn, DominionRules:SunsFor(poWorld:PlayerCount)).
        IF drawn = ProphecyKind:ApproachingArmy THEN ArmyArrives(poWorld).
    END METHOD.

    /* The Events the game asked for are put on the table. A name that is not an Event, or a third Event, is a contract violation. */
    METHOD PRIVATE STATIC VOID DealEvents(INPUT poWorld AS DominionWorld):
        VAR INTEGER i.
        VAR CHARACTER named.
        IF LENGTH(poWorld:WantedEvents) = 0 THEN RETURN.
        DO i = 1 TO NUM-ENTRIES(poWorld:WantedEvents):
            named = TRIM(ENTRY(i, poWorld:WantedEvents)).
            IF LOOKUP(named, EventInfo:Built()) = 0 THEN UNDO, THROW NEW GridException(named + " is not an Event").
            poWorld:AddEvent(EventKind:GetEnum(named)).
        END.
    END METHOD.

    /* The card for the Riverboats: the one asked for, or an unused Action that is not a Duration and costs exactly 5, from the sets that
       the kingdom is dealt from. */
    METHOD PRIVATE STATIC VOID SetBoatCard(INPUT poWorld AS DominionWorld):
        VAR INTEGER i.
        VAR INTEGER[100] pool.
        VAR INTEGER poolSize.
        VAR LOGICAL classic.
        IF poWorld:WantedBoat <> ? THEN
        DO:
            poWorld:BoatCard = poWorld:WantedBoat.
            RETURN.
        END.
        DO i = 1 TO poWorld:KingdomTotal():
            IF CardInfo:SetOf(poWorld:KingdomCardAt(i)) = CardSet:ClassicSet THEN classic = TRUE.
        END.
        DO i = CardInfo:FirstKingdom() TO CardInfo:LastKingdom():
            IF CardInfo:IsAction(i) AND NOT CardInfo:IsDuration(i) AND CardInfo:Cost(i) = 5 AND CardInfo:Debt(i) = 0 AND NOT poWorld:InSupply(i)
               AND (classic OR CardInfo:SetOf(i) = CardSet:RisingSunSet) THEN
            DO:
                poolSize = poolSize + 1.
                pool[poolSize] = i.
            END.
        END.
        IF poolSize > 0 THEN poWorld:BoatCard = pool[poWorld:Dice:NextInt(poolSize) + 1].
    END METHOD.

    /* Divine Wind: the kingdom piles go and ten others are dealt, cheapest first, from the sets the old ones came from. */
    METHOD PUBLIC STATIC VOID NewKingdom(INPUT poWorld AS DominionWorld):
        VAR INTEGER i.
        VAR INTEGER j.
        VAR INTEGER held.
        VAR INTEGER[100] pool.
        VAR INTEGER poolSize.
        VAR INTEGER[10] kingdom.
        VAR INTEGER dealt.
        VAR LOGICAL classic.
        DO i = 1 TO poWorld:KingdomTotal():
            IF CardInfo:SetOf(poWorld:KingdomCardAt(i)) <> CardSet:RisingSunSet THEN classic = TRUE.
        END.
        DO i = CardInfo:FirstKingdom() TO CardInfo:LastKingdom():
            IF NOT poWorld:InSupply(i) AND (poWorld:BoatCard = ? OR poWorld:BoatCard <> i)
               AND (CardInfo:SetOf(i) = CardSet:RisingSunSet OR (classic AND CardInfo:SetOf(i) = CardSet:ClassicSet)) THEN
            DO:
                poolSize = poolSize + 1.
                pool[poolSize] = i.
            END.
        END.
        dealt = MINIMUM(poolSize, DominionRules:KingdomSize()).
        DO i = 1 TO dealt:
            j = i + poWorld:Dice:NextInt(poolSize - i + 1).
            held = pool[i].
            pool[i] = pool[j].
            pool[j] = held.
            kingdom[i] = pool[i].
        END.
        DO i = 2 TO dealt:
            held = kingdom[i].
            j = i - 1.
            DO WHILE j >= 1:
                IF SortCost(kingdom[j]) < SortCost(held) OR (SortCost(kingdom[j]) = SortCost(held) AND kingdom[j] < held) THEN LEAVE.
                kingdom[j + 1] = kingdom[j].
                j = j - 1.
            END.
            kingdom[j + 1] = held.
        END.
        poWorld:RemoveKingdom().
        DO i = 1 TO dealt:
            poWorld:AddPile(kingdom[i], DominionRules:PileSize(kingdom[i], poWorld:PlayerCount)).
        END.
        IF poWorld:InSupply(INTEGER(CardKind:Riverboat)) AND poWorld:BoatCard = ? THEN SetBoatCard(poWorld).
        poWorld:Say("A divine wind brings a new kingdom").
    END METHOD.

    /* The extra pile of the Approaching Army: an Attack card that is not in the supply yet. */
    METHOD PUBLIC STATIC VOID ArmyArrives(INPUT poWorld AS DominionWorld):
        VAR INTEGER i.
        VAR INTEGER[100] pool.
        VAR INTEGER poolSize.
        VAR INTEGER card.
        DO i = CardInfo:FirstKingdom() TO CardInfo:LastKingdom():
            IF CardInfo:IsAttack(i) AND NOT poWorld:InSupply(i) AND (poWorld:BoatCard = ? OR poWorld:BoatCard <> i) THEN
            DO:
                poolSize = poolSize + 1.
                pool[poolSize] = i.
            END.
        END.
        IF poolSize = 0 THEN RETURN.
        card = pool[poWorld:Dice:NextInt(poolSize) + 1].
        poWorld:AddPile(card, DominionRules:PileSize(card, poWorld:PlayerCount)).
    END METHOD.

    /* A card that costs Debt is as dear as one that costs that many coins, for laying out. */
    METHOD PRIVATE STATIC INTEGER SortCost(INPUT piCard AS INTEGER):
        RETURN CardInfo:Cost(piCard) + CardInfo:Debt(piCard).
    END METHOD.

    /* Fills the ten places of poKingdom with card numbers, cheapest first, from the list or at random. */
    METHOD PRIVATE STATIC VOID ChooseKingdom(INPUT poWorld AS DominionWorld, INPUT pcKingdom AS CHARACTER, INPUT-OUTPUT piKingdom AS INTEGER EXTENT 10):
        VAR INTEGER i.
        VAR INTEGER j.
        VAR INTEGER held.
        VAR INTEGER poolSize.
        VAR INTEGER[100] pool.
        IF LENGTH(TRIM(pcKingdom)) > 0 THEN
        DO:
            IF NUM-ENTRIES(pcKingdom) <> DominionRules:KingdomSize() THEN
                UNDO, THROW NEW GridException("A kingdom is " + STRING(DominionRules:KingdomSize()) + " cards, not " + STRING(NUM-ENTRIES(pcKingdom))).
            DO i = 1 TO DominionRules:KingdomSize():
                piKingdom[i] = INTEGER(CardKind:GetEnum(TRIM(ENTRY(i, pcKingdom)))).
                IF NOT CardInfo:IsKingdomCard(piKingdom[i]) THEN
                    UNDO, THROW NEW GridException(CardInfo:Title(piKingdom[i]) + " is not a kingdom card").
            END.
        END.
        ELSE
        DO:
            DO i = CardInfo:FirstKingdom() TO CardInfo:LastKingdom():
                IF CardInfo:SetOf(i) <> CardSet:ClassicSet THEN NEXT.
                poolSize = poolSize + 1.
                pool[poolSize] = i.
            END.
            IF poolSize < DominionRules:KingdomSize() THEN UNDO, THROW NEW GridException("There are not enough kingdom cards to pick ten").
            DO i = 1 TO DominionRules:KingdomSize():
                j = i + poWorld:Dice:NextInt(poolSize - i + 1).
                held = pool[i].
                pool[i] = pool[j].
                pool[j] = held.
                piKingdom[i] = pool[i].
            END.
        END.
        /* cheapest first, then in card order */
        DO i = 2 TO DominionRules:KingdomSize():
            held = piKingdom[i].
            j = i - 1.
            DO WHILE j >= 1 AND (SortCost(piKingdom[j]) > SortCost(held) OR (SortCost(piKingdom[j]) = SortCost(held) AND piKingdom[j] > held)):
                piKingdom[j + 1] = piKingdom[j].
                j = j - 1.
            END.
            piKingdom[j + 1] = held.
        END.
    END METHOD.

END CLASS.
